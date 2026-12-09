# Spend and Rate Limits

> Preview service. See `SKILL.md`'s source/status note.

## How limits work

`models.limits` is a list; each limit counts the requests it applies to and keeps one running balance ("bucket") per distinct combination of whatever it's grouped by. **A request must have room in EVERY limit that counts it** — any one limit being out of room refuses the request.

```json
{
  "id": "per-user-daily",
  "group_by": ["identity.caller_id"],
  "entries": [{ "spend": [{ "amount": "25", "unit": "USD", "period": "day" }] }]
}
```

| Field | Required | Notes |
| --- | --- | --- |
| `id` | Yes | Unique across the policy's filtering/limits/routing IDs combined. Appears in headers, errors, logs, metrics. |
| `group_by` | Yes | Keys each getting their own bucket; `[]` = one shared bucket for everything the limit counts. Max 8 keys. |
| `match` | No | Narrows which requests the limit counts at all (omit = counts everything through the gateway). Can use `*` wildcards. |
| `entries` | Yes | ≥1 entries, each with the caps for the buckets it selects. |

### Keys for `group_by`/`match`

`identity.<label>` (an authorizer-declared label), `model` (the model that actually served it, however named), `user_model` (the alias/group name the caller sent — direct inference-profile requests have no `user_model` and are never counted by a limit keyed on it), `api` (`messages`/`chat_completions`/`responses`), `provider` (a declared `provider_id`). **No `geo`/`region` key exists** — group/match by `provider` instead, since each Bedrock provider already pins one geo.

### Entries and specificity

An entry's own `match` can only name the limit's `group_by` keys, and compares exactly (no `*`). When several entries could match the same bucket, **the one naming the most keys wins** — use this for a default-plus-override pattern:

```json
{ "id": "per-team-monthly", "group_by": ["identity.team"], "entries": [
  { "spend": [{ "amount": "500", "unit": "USD", "period": "month" }] },
  { "match": { "identity.team": "research" }, "spend": [{ "amount": "5000", "unit": "USD", "period": "month" }] }
]}
```
Two entries that could tie (same key count, or neither's keys are a subset of the other's) are refused at version-creation time.

## Caps

Each entry holds `spend` caps, `rate` caps, or both.

| | Spend | Rate |
| --- | --- | --- |
| `amount` | Decimal string, ≤9 decimal places, positive | Whole-number string, ≥"1" |
| `unit` | `USD` | `requests` |
| `refill` | `windowed` (default) or `continuous` | `continuous` (default) or `windowed` |
| `starts` | Optional UTC instant; required with a duration `period` | same |

**No token-per-minute caps** (`"unit": "tokens"` doesn't exist) — only dollars or request counts.

### Periods

Calendar (UTC): `minute`/`hour`/`day`/`week` (Monday start)/`month` (1st-of-month start) — OR an ISO 8601 duration of whole minutes/hours/days from 1 minute to 30 days (e.g. `PT6H`, `P10D`), which needs `starts` to anchor its windows. **A `month` cap must be `windowed`** — a calendar month has no fixed length for continuous refill math.

### Windowed vs continuous

- `windowed`: full at period start, not refilled again until the next period — a $25/day windowed cap refuses everyone past $25 until 00:00 UTC.
- `continuous`: refills steadily at `amount`/`period` up to `amount` — e.g. 60 req/min continuous ≈ 1 req/sec, smoothing bursts; a continuous $1/min spend cap stops a burst from eating a whole day's windowed budget at once.

Stack multiple caps in one entry (e.g. a daily $ cap PLUS a per-minute request cap) — a request needs room in each.

## How cost is calculated and charged

- Bedrock models: the Region's published on-demand price for the model/service-tier that actually served it, on actual tokens used (input + output + prompt-cache reads/writes).
- Third-party models: the rate card named in the policy (`references/routing-and-providers.md`). A model with no price in its card is charged $0 and spends nothing from a dollar limit.
- **If a dollar limit covers a model with no price, the request is refused `503` rather than served unmetered.**

### Charging timeline

1. **Admission**: $0 charged to dollar limits, 1 request charged to rate limits. A dollar limit admits as long as it isn't already overdrawn.
2. **While streaming**: cost accrues as input, then output, is produced.
3. **At completion**: the balance is corrected to the final real cost.

**Consequence: a dollar limit CAN go negative.** A request costing more than the remaining balance still runs; the balance goes negative; the NEXT request is refused until it refills back to ≥0. Concurrent requests admitted together can each overdraw independently. Size caps with this margin in mind for long-output/long-running requests. A rate limit, by contrast, charges 1 at admission, so it never lets a request push it below zero.

### Fail-closed

If the gateway can't check limits for a request, it refuses `503 admission_unavailable` (safe to retry) rather than running it unmetered — never "fails open."

### Per-Region

A gateway and every balance it keeps belongs to one Region. Traffic through the same gateway concept in another Region has entirely separate balances.

## What happens on refusal

- `429`, body shaped like the called API (OpenAI `error.code` / Anthropic message both start with `gateway_spending_limit_exceeded` — same code for both spend AND rate limits).
- `x-amzn-gateway-refusal: gateway_spending_limit_exceeded` header — check this to tell a gateway refusal from a model's own throttle, since both can look like a generic `429`.
- `retry-after`: seconds until first possible admission (can be many hours for a daily windowed cap). When >60s, also `x-should-retry: false` so OpenAI/Anthropic SDKs don't auto-resend.

## Limit response headers (every governed response)

| Header | Meaning |
| --- | --- |
| `x-amzn-gateway-limit-name` | `id` of the limit closest to running out (allowed) or the one that refused |
| `x-amzn-gateway-limit`, `-unit` | Cap amount, `usd`/`requests` |
| `x-amzn-gateway-limit-remaining` | Balance left (never shown below 0); for $ caps, balance BEFORE this request's cost |
| `x-amzn-gateway-limit-used-percent` | 1 decimal place, `100.0` = exhausted/overdrawn |
| `x-amzn-gateway-limit-refill`, `-reset-at` | `daily`/`monthly`/`continuous`/`windowed`; Unix seconds when the window ends |

Claude Code reads `anthropic-ratelimit-unified-*` mirrors of these (own usage warnings from 75%). Codex reads `x-codex-primary-used-percent`/`-window-minutes`/`-reset-at`. **Callers from other AWS accounts only see limit details for limits grouped by an identity label (their own balance) — shared limits (e.g. org-wide) show them a generic refusal with no limit/gateway name.**

## Crediting a stuck caller's balance

`UpdateGatewayLimitBalance` adds to ONE bucket of ONE cap in the active version — e.g. to unblock someone who ran out. It adds to the current window's balance; does NOT change the cap, restart the period, or exceed the cap amount.

```json
POST /gateways/<id>/limit-balance
{
  "limitId": "per-session-daily",
  "dimensions": { "identity.session_id": "AROAEXAMPLEID:jane" },
  "cap": { "kind": "SPEND", "unit": "USD", "period": "day", "refill": "WINDOWED" },
  "credit": { "amount": "5" },
  "reason": "Approved by manager",
  "clientToken": "..."
}
```
`credit` is `{"amount": "<n>"}` or `{"full": {}}` (top up to the cap). `result`: `CREDITED` / `NOT_CREDITED` (safe to retry) / `UNKNOWN`.

**Only `windowed` caps with period `day`/`week`/`month` can be credited** — never continuous caps or duration periods. Max 3 credits per bucket per daily window, 10 per weekly/monthly window. Max single credit $1,000,000 (or 1,000,000,000 requests).

> **Critical gotcha**: `dimensions` must match the EXACT value the gateway reads for that caller, or the call still returns `CREDITED` but credits a bucket nothing uses — the user stays refused with no error telling you why. For IAM, `aws:PrincipalArn` resolves to the role ARN (not the STS assumed-role session ARN); `aws:userid` is `<role-id>:<session-name>`. **Find the right value** by reading the caller's `bedrock.identity.<label>` attributes from gateway logs (`references/monitoring-and-iam.md`) or running `SimulateGatewayPolicy` with the caller's attributes and reading `results[].limits[].checks[].dimensions`.

## Quotas

| Resource | Quota |
| --- | --- |
| Limits per policy | 100 |
| Entries per limit | 100 |
| `group_by` keys per limit | 8 |
| Active buckets per account per Region | 100,000 default, up to 1,000,000 on request |

A request that would create a new bucket past the account's quota is refused `400`, `x-amzn-ErrorType: ServiceQuotaExceededException`, code `gateway_bucket_quota_exceeded` (requests reusing an existing bucket are unaffected). This refusal does NOT appear in the `GatewayRefusals` CloudWatch metric — only in gateway logs.

## Worked examples

**Per-user daily**: `group_by: ["identity.session_id"]`, one entry `$10/day`.
**Per-team monthly with an override**: `group_by: ["identity.team"]`, default `$2000/month` entry plus a `match`-scoped `$10000/month` entry for `platform`.
**Org-wide shared cap + burst guard**: `group_by: []`, one entry with TWO caps: `$50000/month` windowed AND `$100/hour` continuous (stops a runaway job from blowing the whole month in an afternoon).
**Per-caller rate limit**: `group_by: ["identity.caller_id"]`, `rate: [{ "amount": "60", "unit": "requests", "period": "minute" }]` (continuous, so ~1/sec, smoothing bursts).
**Cap one alias regardless of which model it currently points to**: `group_by: ["user_model"]`, `match: { "user_model": "claude-eng-auto" }` — note a request naming a model/profile directly isn't counted here; key on `model` instead to cap "however named."
