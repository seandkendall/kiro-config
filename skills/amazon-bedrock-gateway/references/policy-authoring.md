# Policy Authoring: Structure, Lifecycle, Aliases, Target Filtering

> Preview service. See `SKILL.md`'s source/status note before treating anything here as GA behavior.

## Getting-started tutorial

Prerequisites: your account admitted to the preview in the Region you use; curl 7.75+ (SigV4 signing) and `jq`; credentials exported (`AWS_REGION`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`); IAM permissions for both the control plane actions and `bedrock:InvokeModel`/`bedrock:ListGatewayModels` on the gateway plus `bedrock:InvokeModel` on the inference profile and its foundation models (see `references/monitoring-and-iam.md` for the full action list).

```bash
export AWS_REGION=us-east-1
CP="https://bedrock.${AWS_REGION}.amazonaws.com"      # control plane
RT="https://bedrock-runtime.${AWS_REGION}.amazonaws.com"  # gateway path lives here
SIGN=(--aws-sigv4 "aws:amz:${AWS_REGION}:bedrock" --user "${AWS_ACCESS_KEY_ID}:${AWS_SECRET_ACCESS_KEY}" -H "x-amz-security-token: ${AWS_SESSION_TOKEN}")
```

1. **Create the gateway** (name: 1-30 letters/digits, single hyphens between):

   ```bash
   curl -sS "${SIGN[@]}" -X POST "$CP/gateways" -H 'content-type: application/json' \
     --data-binary "{\"name\": \"getting-started\", \"clientToken\": \"$(uuidgen)\"}"
   # -> {"gatewayId": "gw_...", "gatewayArn": "...", "status": "ACTIVE", ...}
   GW=gw_EXAMPLE1234567890abcd
   ```

   `status: ACTIVE` on the gateway resource itself just means it exists; it still serves nothing until a policy version is active (`GetGateway.activePolicyVersion`).

2. **Write `policy.json`** — see the Quick Start example in `SKILL.md`, or a fuller one below.

3. **Dry-run validate** (stores nothing, ignores `clientToken`):

   ```bash
   jq -n --rawfile doc policy.json '{policyDocument: $doc, dryRun: true}' > dry-run.json
   curl -sS "${SIGN[@]}" -X POST "$CP/gateways/$GW/policy-versions" -H 'content-type: application/json' --data-binary @dry-run.json
   ```

   **Always returns HTTP 202 whether valid or not — read the `errors` array, not the status code.** `{ "errors": [], "warnings": [] }` means valid. Each finding has a `location` (JSON path, e.g. `$.models.limits[0].entries[0].spend[0].amount`) and a `message`.

4. **(Optional) Simulate** sample requests against the draft — see "Simulate a policy" below — before spending a version slot on it.

5. **Create the real version** (same body, no `dryRun`, with a `clientToken`):

   ```bash
   jq -n --rawfile doc policy.json --arg t "$(uuidgen)" '{policyDocument: $doc, description: "...", clientToken: $t}' > create.json
   curl -sS "${SIGN[@]}" -X POST "$CP/gateways/$GW/policy-versions" -H 'content-type: application/json' --data-binary @create.json
   # -> {"policyVersion": "1", "status": "CREATING", ...}
   ```

   If the document has errors, this call fails with `ValidationException` and nothing is stored — unlike a dry run, an invalid real create does NOT return 202.

6. **Poll until `READY`**:

   ```bash
   until [ "$(curl -sS "${SIGN[@]}" "$CP/gateways/$GW/policy-versions/1" | jq -r .status)" = READY ]; do sleep 2; done
   ```

   If it becomes `FAILED`, read `statusReason`, then delete it — a failed version still counts toward the per-gateway version quota (1,000) until deleted.

7. **Activate**:

   ```bash
   curl -sS "${SIGN[@]}" -X PATCH "$CP/gateways/$GW" -H 'content-type: application/json' \
     --data-binary "{\"activePolicyVersion\": \"1\", \"clientToken\": \"$(uuidgen)\"}"
   ```

   **Wait ~60 seconds before relying on it everywhere** — each host serving the gateway picks up the change on its own schedule.

8. **Send a request and read the headers** — see `SKILL.md` Quick Start and `references/client-integration.md`. Check `x-amzn-gateway-*` response headers (`references/spend-and-rate-limits.md` has the full table).

9. **Clean up**: `DELETE $CP/gateways/$GW` — deletes all policy versions and turns off logging; returns 202 with status `DELETING`, finishes in the background.

## Policy document structure

```json
{
  "schema_version": 1,
  "gateway": {
    "authorizers": [ /* exactly one */ ],
    "resource_based_policy": { /* optional IAM resource policy, required for CUSTOM_JWT */ },
    "owner_role_arn": "arn:aws:iam::ACCOUNT:role/..."   /* optional, for AWS Marketplace auto-subscribe */
  },
  "models": {
    "resource_providers": [ /* 1-8 providers */ ],
    "user_models": { "allow_provider_model_passthrough": true, "model_groups": [] },
    "target_filtering": [ /* up to 128 nodes */ ],
    "limits": [ /* up to 100 */ ],
    "routing": [ /* up to 32 rules, all types combined */ ]
  }
}
```

Hard rules that apply everywhere:

- **Every object is closed.** An unrecognized field (including a typo) is an error, not ignored. A duplicate key anywhere is also an error.
- **Amounts are JSON strings**, e.g. `"10"` or `"0.25"`, never bare numbers.
- **IDs** (in `target_filtering`, `limits`, `routing`) are unique across all three lists combined, lowercase letters/digits/`-` only, never `serve` or `refuse`.
- **Document size** ≤ 256 KiB of text.

## Policy versions: immutability, status, activation

- Version numbers are decimal strings (`"1"`, `"2"`...), monotonic, never reused even after deletion.
- A version is immutable once stored — to change anything, create and activate a new version.
- `GetGatewayPolicyVersion` returns the document byte-for-byte as sent, except an embedded `resource_based_policy`, which IAM re-renders with principals shown its own way.
- Status: `CREATING` → `READY` (activatable) or `FAILED` (read `statusReason`, then delete) → `DELETING`.
- Creating a version never changes enforcement — only `UpdateGateway { activePolicyVersion }` does.
- `GetGateway.activePolicyVersion` is the ONLY authoritative record of what's enforced right now; `GetGatewayPolicyVersion`/`ListGatewayPolicyVersions` don't say whether a version is active.

### Activating a version

```
PATCH /gateways/<id>  { "activePolicyVersion": "2", "expectedPolicyVersion": "1", "clientToken": "..." }
```

- The target version must be `READY`, or this fails with `ConflictException`.
- `expectedPolicyVersion` is optional optimistic-concurrency: if the gateway's actual active version doesn't match, the call fails with `ConflictException` and nothing changes. Omit it to switch regardless, or when there's no active version yet.
- Requires `iam:PassRole` for every IAM role the version names (a `CUSTOM_JWT` authorizer's `role_arn`, a custom provider's credential role, `owner_role_arn`). Creating a version does NOT check this — only activating does, so a version can be stored by someone who can't activate it.
- **Some fields can be stored but never activated** in the current preview. Activation is refused outright if the version contains: a `LAMBDA` authorizer; `bedrock_prompt_router`/`lambda_router` model groups (use `alias` instead); top-level `orchestration`, `response`, or limit `notifications`; on a custom provider: `model_mapping`, an operation `path`, `private_endpoint`; a second `weighted` routing rule; `circuit_breaker` rules unless enabled for the account; limits with >100 total caps; a `rate_card_ref` to a card that doesn't exist. A dry run's first warning calls these out explicitly.
- Idempotent: retrying with the same `clientToken` + same request returns the original result.

### Rollback

No separate rollback API — just activate an earlier `READY` version:
```
PATCH /gateways/<id>  { "activePolicyVersion": "1", "expectedPolicyVersion": "2" }
```

### What activation does to running limit balances

| Change | Effect |
| --- | --- |
| Raise a cap's amount | Current balance kept as-is, NOT topped up by the difference. A refused caller stays refused until refill. |
| Lower a cap's amount | Balance clamped down to the new amount; an already-overdrawn balance stays overdrawn. |
| Change a limit's `id`, `group_by`, an entry's `match`, or a cap's `period`/`refill`/`unit` | Treated as a brand-new limit — every bucket starts full. |
| Change the authorizer's settings/labels | Every bucket starts fresh (reverting restores the old balances). |

## Validate (dry run)

Same `CreateGatewayPolicyVersion` call, `dryRun: true`. Returns `errors` (blocking: the document can't mean what it appears to — misspelling, wrong type, duplicate `id`, two entries that both decide the same bucket) and `warnings` (valid but probably not intended — an unreachable model group, a filter node that drops every target, a dead retry entry, a label that might carry PII). Max 100 findings per list. Warnings never block; errors without `dryRun` fail the real create with `ValidationException` and store nothing.

## Simulate a policy (`SimulateGatewayPolicy`)

Runs up to 10 sample requests against one of: the live active policy (`{"activePolicy": {}}`), a specific stored version (`{"policyVersion": "3"}`), or an unstored draft (`{"policyDocument": "<json string>"}` — checked like a create, so an invalid draft is refused outright). **Serves nothing, charges nothing, calls no model.**

Each sample needs `model`, `api` (`MESSAGES`/`CHAT_COMPLETIONS`/`RESPONSES`), and `caller.attributes` (the raw values a real credential would present — nothing is actually authenticated). Optional: `assumedBalances` (pretend a bucket has this much left, to test an out-of-budget caller without spending anything — can be negative for a spend cap, since real spend-limit refusal only triggers once overdrawn), `routingPins` (force a weighted rule's outcome), `sampleId`.

Result per sample: `decision` (`ROUTED`/`REFUSED` with the real HTTP status/code/summary a live request would get), `resolvedModel`, `caller.labels`/`missingLabels`, `targets[]` (every candidate target with `ELIGIBLE`/`NO_ROOM`/`FILTERED`/etc. and which rule decided it), `limits[]` (every limit's bucket, cap, and remaining), `routing[]`, `assumedBalanceEffects[]`.

**Limits of simulation**: doesn't check real IAM permissions (use the IAM policy simulator for that) or quotas enforced outside the policy (Bedrock service quotas); uses exactly the attributes you supply (for an IAM role session, `aws:PrincipalArn` is the **role's** ARN, not the assumed-role session ARN — a common source of "simulation passes, real request fails" confusion); weighted routing is random unless pinned.

## Define aliases and control passthrough

```json
"user_models": {
  "allow_provider_model_passthrough": true,
  "model_groups": [
    { "name": "claude-default", "type": "alias", "model": "anthropic.claude-sonnet-4-5" },
    { "name": "anthropic.claude-haiku-4-5", "type": "alias", "model": "anthropic.claude-haiku-4-5" }
  ]
}
```

- `model` is always a **foundation model ID**, never an inference profile ID or ARN, and never contains `*`. The provider's own `geo` decides which inference profile actually serves it.
- `name` ≤ 128 bytes, lowercase letters/digits/`.`/`_`/`-`/`:`, unique in the policy, can't start with a reserved geo prefix (`us.`, `global.`, etc.).
- To let existing clients keep sending a bare model ID unchanged, define an alias whose `name` equals that exact ID (second example above).
- `allow_provider_model_passthrough` defaults to `true` — callers can also name a system inference profile directly (`us.anthropic.claude-haiku-4-5`) or a third-party model, as long as a matching provider is declared. Set it `false` to serve ONLY your defined aliases.
- `bedrock_prompt_router` and `lambda_router` group types exist in the schema but can never be activated — use `alias` only.
- **Redirecting**: change an alias's `model` in a new version and activate it — every caller moves within ~60s, with zero client changes. Responses still report the name the caller sent (the alias), so check gateway logs to see which model actually served a request.

## Target filtering: narrow who reaches what

A *target* = one model on one provider in one geo. `target_filtering` is a list of filter nodes; each either **keeps everything except matches** (`type: "keep_by_default"` + `drop_if_any_match`) or **drops everything except matches** (`type: "drop_by_default"` + `keep_if_any_match"`), optionally scoped (`scope`) to a subset of requests. With zero nodes, nothing is narrowed. If every node removes all of a request's candidates, it's refused with `400 gateway_unroutable_request`.

Selector keys: `identity.<label>`, `model` (foundation model ID, trailing `*` allowed), `user_model` (the alias name the caller sent — a request naming an inference profile directly has no `user_model` and never matches on it), `api` (`messages`/`chat_completions`/`responses`), `provider` (a declared `provider_id`, or `*`). A key with no value for a given request matches nothing for it.

```json
"target_filtering": [
  { "id": "contractors-no-opus", "type": "keep_by_default",
    "drop_if_any_match": [{ "identity.job_family": "contractor", "model": "anthropic.claude-opus-*" }] },
  { "id": "approved-models-only", "type": "drop_by_default",
    "keep_if_any_match": [{ "model": ["anthropic.claude-sonnet-4-5", "anthropic.claude-haiku-4-5"] }] }
]
```

**Target filtering is config, not IAM authorization.** The order of evaluation is: (1) IAM decides whether the caller may use the gateway at all; (2) the policy resolves the model name and target filtering narrows candidates; (3) IAM authorizes *every remaining* candidate at once — if IAM denies any one of them, the whole request fails `403 access_denied`, the gateway never silently skips a denied target. Filtering just makes a multi-target alias resolve to a *different* allowed target instead of failing on a denied one — it is never a substitute for actually denying the model in IAM.

Model listings (`GET .../v1/models`) are per-caller, post-filtering, and never show a bare model ID or check spend limits (a model whose budget is exhausted still appears listed; calling it gets `429`).
