# Reliability: Retries, Failover, Circuit Breakers

> Preview service. See `SKILL.md`'s source/status note.

All three are **off by default**, turned on per-provider/per-rule in the policy. None of them ever changes the model a request runs on — only the provider, and only when you've configured it to.

| Feature | Where | What | Availability |
| --- | --- | --- | --- |
| Same-provider retry | `retry` on a provider | Retry a failed attempt, same provider+model | All accounts |
| Failover | `failover` routing rule | After a failed attempt, send once to the same model on a backup provider | All accounts |
| Circuit breaker | `circuit_breaker` routing rule | While recent health is poor, send NEW requests to a backup before even trying | Account opt-in required |

**Order of operations**: pick first provider (or a circuit breaker's backup if open) → send → retry same provider/model if the failure matches a listed status → if still failed and a `failover` rule covers it, send once to a backup (no retries there). Max 4 attempts total per request (1 first + up to 2 retries + 1 failover), all within a 30-second window. Every attempt only charges your limits for work actually served — retries/failover never double-charge or bypass limits (a backup whose limits are full is skipped).

## Same-provider retries

```json
{ "provider_id": "bedrock-us", "type": "connector", "connector_id": "bedrock-runtime", "geo": "us",
  "retry": [{ "on_status": [503, 529], "max_retries": 1 }] }
```
- `on_status`: `429`/`503`/`529` only (these mean "refused before doing any work"; other statuses are rejected at policy-creation time — another 5xx might mean it DID run, so retrying could double-charge; another 4xx won't succeed on retry anyway).
- `max_retries`: 0-2, and the SERVICE caps every request at 1 retry on Bedrock/third-party regardless of what the policy says.
- Waits: random up to 8s between attempts, ≤10s total waiting, honors a provider's own `Retry-After` up to 2s (a longer one ends retries and passes through to the caller). Everything (incl. failover) must fit in 30s total.
- A client can send `x-amzn-gateway-max-retries: <n>` to LOWER (never raise) its own retry count; `0` disables retries for that request.

**On Bedrock**, only capacity refusals at the START of a STREAMING request are retried (reported as `503` on Chat Completions/Responses, `529` on Messages — list both). A Bedrock `429` is a quota refusal, never retried (listing it has no effect and warns). Non-streaming, background, server-side-tool, and mid-stream failures are never retried.

**On third-party endpoints**, listing a status is YOUR statement that the endpoint didn't process the request. Retried: the endpoint's own `429`/`503`/`529`. NOT retried: a response ≥5s after sending (might have run); `402` or an out-of-quota `429` (→ `424 third_party_quota_exhausted` instead, only fixable by you); connection/DNS/TLS/timeout failures; anything after the response starts. Retries per endpoint are rationed (a cold host makes none until ~10 prior successes; ~6/minute per caller account per Region after an initial burst of 30) — list `429` on an endpoint only where one quick gateway-side retry beats the client SDK's own backoff.

### Retry response headers

`x-amzn-gateway-retries` (actual retries sent, excludes first attempt/failover/your SDK's own retries), `x-amzn-gateway-retries-effective` (what this request was entitled to — min of policy/service-cap/your `max-retries` header), `x-amzn-gateway-retry-reason` (on failure only — `not_retryable`/`retry_unsafe`/`status_not_listed`/`client_limited`/`retries_suspended`/`retries_throttled`/`insufficient_time`; unrecognized values = no specific action needed), `retry-after`/`retry-after-ms`, `x-should-retry`.

## Failover to a backup provider

```json
{ "id": "openai-to-bedrock", "type": "failover", "api": ["responses"],
  "model": "gpt-latest", "provider": "openai", "to": ["bedrock-us"], "sealed_reasoning": "strip" }
```
- **Responses API only.** `model` is an ID or alias name (covers it under every name callers send). `to`: 1-7 backups in order, first-passing wins. One `failover` rule per (model, provider) pair; max 32 routing rules of all types combined per policy.
- **Fails over**: a 5xx (incl. 529) within 5s, an endpoint 3xx, or a non-quota endpoint `429` within 5s, or a connect failure.
- **Doesn't fail over**: other 4xx, `402`/out-of-quota `429`, a failure ≥5s after sending, anything after the response started.
- **Never moved at all**: requests naming an inference profile directly, stateful Responses requests (`store`/`previous_response_id`), and Messages/Chat Completions requests.
- Checks before trying a backup: it serves the model and accepts this exact request shape (e.g. an endpoint rejects `web_search`); it can read the request's encrypted reasoning or `strip` removes it; its circuit is closed if tracked; it has limit room. If no `to` entry passes, the caller sees the FIRST provider's original failure.
- Once the backup's response has STARTED, any later failure is reported as the backup's own (not masked). An unresponsive backup holds the caller up to 2 min (streamed) / 15 min (non-streamed).
- A backup broken by its OWN config (bad key/role/endpoint/model name) is retried on EVERY failover until fixed — watch `GatewayFailovers`/`GatewayInvocationAttempts` metrics for it.
- `failover` is the ONLY rule that can move a request between Bedrock **geographies** (e.g. `us` → `global`).

## Circuit breakers (account opt-in)

```json
{ "id": "cb-gpt-oss", "type": "circuit_breaker", "api": ["responses"],
  "model": "openai.gpt-oss-120b", "provider": "bedrock-us", "to": ["groq"],
  "open_when": { "health_below_percent": 80, "health_window": "PT10M" },
  "open_period": "PT1H", "close_after_successes": 3, "sealed_reasoning": "send" }
```
| Field | Range | |
| --- | --- | --- |
| `open_when.health_below_percent` | 1-95 | Circuit opens when success rate drops BELOW this (it's a health threshold, not a failure-rate threshold: `80` means <80% success opens it) |
| `open_when.health_window` | `PT5M`-`PT1H` | Trailing window health is measured over |
| `open_period` | `PT1H`-`PT12H` | How long it stays open before a real test request |
| `close_after_successes` | 3-100 | Consecutive test-request successes needed to close |

**Health** = successes ÷ (successes+failures) over the window, counting only each request's FIRST attempt. Counted as failure: 5xx/connect/TLS/DNS/timeout, an endpoint 3xx, a response that breaks off mid-stream. NOT counted: any 4xx (incl. 429), the gateway's own refusals (e.g. a limit 429), abandoned requests, direct-profile requests. A request that fails then succeeds on a gateway RETRY still counts as one failure for health purposes — so a circuit can open even while callers see success. Needs a minimum outcome count before it can open at all: 5 per minute of `health_window`, capped at 100 (so 25 outcomes at 5min window, 50 at 10min, 100 from 20min up) — a threshold below 50 opens late and might not open at all in a partial outage.

**While open**: new requests go to the first `to` entry that can take them (own circuit closed, can serve the request, limit room) — moving further down `to` only while blocked. If nothing in `to` can take it, it runs on the ORIGINAL provider anyway. It's binary, never split, except for test requests. Tracked per (gateway, caller account, provider, model) — accounts sharing a gateway have independent circuits; all token callers share the owner account's circuit. Providers with the same endpoint URL share a circuit; each Bedrock geo has its own.

**Closing**: after `open_period` (+ up to 25% jitter), sends one REAL test request every ~5 min, backing off to 60 min after failed tests. Closes after `close_after_successes` consecutive test successes; traffic returns immediately. A test that fails before starting moves to the serving backup; any other test failure is returned to that caller as-is.

Headers: `x-amzn-gateway-circuit` (`probe` on a test request, `open` when it hit an open circuit — every caller sees this); `x-amzn-gateway-provider` (which `provider_id` actually answered — only the gateway owner's account/token callers see this).

## Encrypted reasoning (`sealed_reasoning`)

One provider can't read another's encrypted reasoning items. Governs what happens to them when a conversation moves providers:

| Value | On | Behavior |
| --- | --- | --- |
| `send` (default for circuit breaker) | circuit breaker | Moves as-is, can fail at the new provider. Encrypted-reasoning turns don't move to an endpoint. Only new Codex conversations move (Codex replays reasoning every turn). |
| `stay` | circuit breaker | A turn carrying encrypted reasoning STAYS on its original provider; only new conversations move. |
| `hold` (default for failover) | failover | Doesn't fail over a request that carries reasoning the backup can't read, or that asks for encrypted reasoning back — so under `hold`, Codex requests (which always ask for it) never fail over. |
| `strip` | both | Removes the encrypted reasoning items the target provider can't read before sending, so the conversation CAN move and later come back; model answers without that reasoning. Also strips Bedrock compaction summaries before a third-party endpoint (context before the compaction point goes too, silently — turn off remote compaction for Codex against endpoint targets if you use `strip`). Only usable when AT MOST ONE third-party endpoint in the policy serves the model (can't tell providers' reasoning apart otherwise). Switching away from `strip` later breaks conversations it already moved, on their next turn.

## Things to know before enabling any of these

- **Blunt tools**: moving a request can break a conversation in flight, miss prompt-cache hits (both when a circuit opens AND when it closes), and change actual cost (providers price "the same model" differently).
- **"Same model" is YOUR claim, not a check.** The gateway only verifies each provider lists the model name — not that they behave identically (output limits, tools, reasoning format, caching can all differ).
- **Stateful Responses requests never move**: `store: true` / `previous_response_id` run on Bedrock only, no retries elsewhere, never test requests; refused `400` if no Bedrock provider exists for the model.
- **IAM applies to EVERY provider a model could run on**, not just the one usually used — a caller denied on any of them is refused every request for that model, so grant across all providers you intend to be eligible.
- Client SDK retries stack on top of the gateway's own — honor `x-should-retry`/`Retry-After` client-side to avoid compounding resends.
- **Always `SimulateGatewayPolicy` before activating** a policy with retry/failover/circuit-breaker rules, to see which providers a sample request is actually eligible for.
