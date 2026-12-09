# Troubleshooting and Quotas

> Preview service. See `SKILL.md`'s source/status note.

## How to read a gateway error

The error body shape follows the API you called, but the refusal CODE is always also in the `x-amzn-gateway-refusal` response header — **read that header, not the body, to tell a gateway refusal from the model's own error**, since e.g. a used-up limit and a model throttle both surface as a generic `429` in the body's `type` field.

- **OpenAI routes**: `error.code` holds the refusal code; `error.message` starts with it too.
- **Anthropic route**: no `code` field exists in Anthropic's error shape, so the `message` starts with the refusal code instead (e.g. `"gateway_spending_limit_exceeded: The request exceeds..."`).
- A response with `x-amzn-gateway-arn` but NO `x-amzn-gateway-refusal` was gateway-governed but failed somewhere else (the model, your own request). No `x-amzn-gateway-*` headers at all means the request never reached a gateway (wrong path, or failed before resolution).

HTTP status is identical across both API shapes for the same refusal code.

## Refusal code reference

### Gateway / path
| Code | Status | Cause → Fix |
| --- | --- | --- |
| `gateway_not_found` | 404 | No such gateway in this Region (or deleted) → check ID and Region; a gateway is served only by the endpoint in ITS Region |
| `gateway_not_configured` | 400 | No active policy version → activate one |
| `gateway_not_supported` | 400 | Hit an endpoint that doesn't serve gateways → use `bedrock-runtime.<region>.amazonaws.com/gateway/<id>/...` |
| `validation_error` | 400 | "path names no gateway id" / "no API served on this path" → check the exact gateway ID format (`gw_`+20 chars) and the supported-paths list in `references/client-integration.md` |
| `gateway_account_stopped` | 403 | AWS stopped serving this account → contact AWS Support |

### Authentication
| Code | Status | Cause → Fix |
| --- | --- | --- |
| (none) | 401 | "does not take this credential" → send a credential the authorizer actually lists |
| (none) | 401 | "Send one credential" → never send two DIFFERENT credentials (same value in both `Authorization`+`x-api-key` is fine, that's one) |
| `invalid_token` | 401 | JWT verification failed → fresh token, check `aud`/`client_id` match the authorizer |
| `insufficient_scope` | 403 | Token lacks a required scope/claim → check `allowed_scopes`/`custom_claims` |
| `gateway_identity_claim_missing` | 403 | Caller has no value for a DECLARED label → every caller needs every declared label's attribute, whether or not a rule uses it (see `references/authentication.md`) |
| `validation_error` | 400 | Identity value unusable as a limit key (>512 bytes, control char, leading/trailing space, multi-valued JWT claim) → fix at the source |

### Authorization
| Code | Status | Cause → Fix |
| --- | --- | --- |
| `access_denied` | 403 | IAM denied the gateway itself → grant `bedrock:InvokeModel` on the gateway ARN (+ resource-based policy too, for cross-account) |
| `access_denied` | 403 | "Model access is not permitted" → grant `InvokeModel` on the inference profile + its foundation models (+ the default project ARN for Responses) |
| `access_denied` | 403 | Denied on a model LISTING → grant `bedrock:ListGatewayModels` |
| `gateway_owner_not_subscribed` | 403 | Cross-account Marketplace model, owner not subscribed → owner subscribes, or set `owner_role_arn` so the gateway can auto-subscribe |
| `gateway_owner_marketplace_denied` | 403 | Marketplace itself denies the owner's account → owner resolves standing with Marketplace |

### Models and routing
| Code | Status | Cause → Fix |
| --- | --- | --- |
| `gateway_model_not_served` | 400 | Not an alias / passthrough off / not a passthrough-eligible name → name an inference profile or an existing alias; ask admin to add one if passthrough is off |
| (none) | 404 | "model does not exist" → profile not offered in this Region/not available to caller → check the gateway's own model listing |
| `validation_error` | 400 | "Application inference profiles are not supported" → use a SYSTEM inference profile or alias, never an app profile ARN |
| `gateway_unroutable_request` | 400 | Target filtering removed every candidate → name a different model, or ask admin to adjust filtering |
| `validation_error` | 400 | "no background request" → remove `"background": true` from a Responses request |

### Limits and quotas
| Code | Status | Cause → Fix |
| --- | --- | --- |
| `gateway_spending_limit_exceeded` | 429 | Spend or rate limit exhausted (SAME code for both) → wait for `retry-after`, or `UpdateGatewayLimitBalance` (verify exact dimension value via simulation first — see `references/spend-and-rate-limits.md`) |
| `gateway_bucket_quota_exceeded` | 400 | New bucket would exceed the account's bucket quota (`x-amzn-ErrorType: ServiceQuotaExceededException`) → request a quota increase; existing-bucket traffic unaffected |
| `gateway_throttled` | 429 | Too much admission/listing traffic for the account at once (`Retry-After: 1`) → short backoff retry |
| `admission_unavailable` | 503 | Limits literally couldn't be checked → fail-closed by design, retry with backoff; persistent → AWS Support with the request ID |

### Third-party providers only
| Code | Status | Cause → Fix |
| --- | --- | --- |
| `third_party_unavailable` | 503 | Endpoint unreachable/credential unreadable/5xx → retry with backoff; admin checks endpoint+secret if it persists |
| `third_party_model_not_found` | 404 | Endpoint doesn't recognize the sent model string → admin checks `endpoint_model` mapping |
| `third_party_credential_rejected` | 424 | Endpoint's own 401/403 on the key → admin rotates/fixes the key or its scope |
| `third_party_credential_denied` | 424 | Gateway couldn't READ the secret → admin checks the secret + the reader role's permissions |
| `third_party_quota_exhausted` | 424 | Provider account out of credit/quota → admin tops up with the provider; retries won't help |
| `third_party_throttled` | 429 | Endpoint-side throttle, or too many concurrent endpoint resolutions → retry per `Retry-After`/client backoff |
| `validation_error` | 400 | Hosted tool (e.g. `web_search`) sent to a third-party model → third-party endpoints run function/custom tools only, strip hosted tools |

### No refusal code
`500 internal_server_error` with `Retry-After: 1` = transient, retry. **A 500 on EVERY request with NO `Retry-After`** can mean the active version uses a schema the service no longer serves (e.g. a `bedrock-runtime` provider missing a now-required `geo`) — dry-run-validate a corrected version and activate it. `503 service_unavailable` with no code = the plan named no runnable target; `SimulateGatewayPolicy` reproduces the same for the same request.

## Common problems

- **"A policy change hasn't taken effect"** — allow ~60s after activation; `GetGateway.activePolicyVersion` is the only authoritative source (NOT `GetGatewayPolicyVersion`); the response's `x-amzn-gateway-limit-name` tells you which version actually ran a given request.
- **"401 for the credential type"** — authorizer/credential mismatch (API key sent to a `sigv4`-only `AWS_IAM` gateway; SigV4 sent to `CUSTOM_JWT`; signed for the wrong service name — must be `bedrock`, not `bedrock-runtime`/`bedrock-mantle`; two different credentials sent at once, e.g. Claude Code's `ANTHROPIC_API_KEY` left set alongside `ANTHROPIC_AUTH_TOKEN`, or Codex's `http_headers` adding `x-api-key` on top of `env_key`).
- **"Model isn't found/served"** — bare model ID → use the inference profile ID or an alias; profile not offered in-Region → check the gateway's model listing; Claude Code/Codex showing a stale model → delete `~/.claude/cache/gateway-models.json` or restart Codex (its catalog caches ~5 min).
- **"retry-after is huge on a limit refusal"** — that's by design for a windowed daily/weekly/monthly cap (can be many hours); it's not a short backoff value, and `x-should-retry: false` tells SDKs not to auto-resend it.
- **"Added balance didn't unblock anyone"** — `dimensions` didn't exactly match the real resolved value; verify via `SimulateGatewayPolicy` first (see `references/spend-and-rate-limits.md`).
- **Control-plane call errors**: `ValidationException` "operation not recognized" = account not yet preview-admitted in this Region (not a config bug); dry run always `202` regardless of validity (check `errors`); `403` naming `bedrock:DeleteResourcePolicy` = the policy-authoring role is missing that specific action; `ConflictException` on activate = version not `READY` yet or `expectedPolicyVersion` mismatch — re-poll/re-check; `ConflictException` on delete = can't delete the active version, activate another first.
- **Getting AWS Support help**: always include the request ID (`x-amzn-requestid`, or `request_id` in an Anthropic error body), the gateway ARN (`x-amzn-gateway-arn`), `x-amzn-gateway-refusal` if present, and `x-amzn-gateway-provider-request-id` for third-party-model issues.

## Quotas

| Resource | Quota | Adjustable |
| --- | --- | --- |
| Gateways per account (per Region) | 10 | No |
| Policy versions retained per gateway (incl. FAILED/DELETING) | 1,000 | No |
| Gateway name | 1-30 ASCII letters/digits, single hyphens between | No |
| Log destinations per gateway | 1 | No |
| Document size | 256 KiB text | No |
| Authorizers per policy | 1 | No |
| Identity labels per authorizer | 5 | No |
| Resource providers | 8 | No |
| Rate cards per policy | 8 | No |
| Target filtering nodes | 128 | No |
| Limits per policy | 100 | No |
| Entries per limit / `group_by` keys per limit | 100 / 8 | No |
| Caps across all limits | 100 | No |
| Routing rules (all types combined) | 32 | No |
| `to` entries in a failover/circuit-breaker rule | 7 | No |
| Retries per retry entry | 2 | No |
| Active limit buckets per account (per Region) | 100,000 | Yes, to 1,000,000 via Support |
| `UpdateGatewayLimitBalance` credits per bucket/cap (daily / weekly-monthly) | 3 / 10 | No |
| Largest single credit | $1,000,000 (spend) / 1,000,000,000 requests (rate) | No |
| Spend cap amount max | 9,007,199.254740991 USD, ≤9 decimals | No |
| Rate cap amount range | 1 to 9,007,199,254,740 requests | No |
| Cap period range | 1 minute to 30 days | No |
| Identity label value | 512 bytes | No |
| Retries per request / total attempts per request / failover hops | 2 / 4 / 1 | No |
| Retry+failover time window | 30 seconds | No |
| `ListGateways`/`ListGatewayPolicyVersions` page size | 1-1,000 (default 100) | No |
| `SimulateGatewayPolicy` samples per call / attributes per sample / assumed balances per sample / routing pins per sample | 10 / 50 / 50 / 20 | No |

Gateway requests ALSO count against plain Bedrock service quotas for the models/profiles they use (gateway traffic to Bedrock counts as cross-Region inference).
