# Monitoring, Logging, and IAM

> Preview service. See `SKILL.md`'s source/status note.

## Gateway logs (per-request records)

Logging is a **setting of the gateway resource** (`loggingConfig`, via `UpdateGateway`), NOT part of the policy — activating a new policy version never changes it, and a policy document containing `observability` is refused outright. Records are OpenTelemetry (OTLP) log records (or spans, if `format: OTEL_TRACES`) delivered to exactly one destination: `s3` (`s3Config.bucketName`/`keyPrefix`, `roleArn`, optional `kmsKeyArn`) or `otlp` (`endpointUri`, `credentialProviderArn` pointing at a Secrets Manager secret of headers, `roleArn`).

### Set up S3 delivery

1. Create the gateway first (need its ARN for the trust policy).
2. An S3 general-purpose bucket in the gateway's Region/account; no bucket policy strictly required, just don't deny `s3:PutObject` to the role.
3. A role Bedrock assumes: trust `bedrock.amazonaws.com`, condition `StringEquals` on `sts:ExternalId` = gateway ARN, `aws:SourceAccount`, `aws:SourceArn` (use `StringEquals` for `SourceArn`, not `ArnEquals`); permissions `s3:PutObject` scoped to `{prefix}/gateway/{gatewayId}/*` and `{prefix}/gateway-traces/{gatewayId}/*`, plus `kms:GenerateDataKey` with a `kms:ViaService: s3.<region>.amazonaws.com` condition if using a customer-managed key.
4. `UpdateGateway { loggingConfig: { destinations: [{ s3: {...}, roleArn, kmsKeyArn? }] } }` — needs `iam:PassRole`. **Bedrock test-writes one empty object** to `{prefix}/gateway/{gatewayId}/amazon-bedrock-gateway-logs-permission-check/` before saving; a failed write means nothing is saved and you get a `ValidationException` naming the broken field. These test objects are left in place afterward.
5. Confirm with `GetGateway`. Records begin within ~5 minutes; turning logging off (`loggingConfig: {}`) stops them within ~5 minutes too.

### Where records land, what's in them

```
{keyPrefix}/gateway/{gatewayId}/year=YYYY/month=MM/day=DD/hour=HH/{objectId}.json.zst
```
(`gateway-traces` instead of `gateway` for `OTEL_TRACES` format.) OTLP JSON Lines, zstd-compressed, one line per request. Hive-style UTC partitions (Athena-friendly) — widen time filters by an hour, since a record's real event time can fall in the hour before its folder. Delivered within ~1 minute of the request ending, at-most-once, never rewritten/deleted (your bucket's lifecycle rules decide retention). Order isn't guaranteed across objects. A broken destination drops records with retry backoff from ~1 min to 15 min; fixing it restores delivery within ~5 min.

Each request produces one `bedrock.gateway.request` record + one `bedrock.gateway.policy` record per limit it was charged against. Key `bedrock.gateway.request` attributes: `bedrock.request.key` (unique per request, count by this), `bedrock.request.id`, `bedrock.request.status` (`settled`/`refused`/`failed`), `bedrock.request.api`, `gen_ai.request.model` (what caller asked for), `bedrock.model.served` (what actually served it — use this to see what an alias resolved to), `gen_ai.usage.input_tokens`/`output_tokens`/cache read+write, `bedrock.request.cost` (USD, 0 on refusal), `bedrock.identity.<label>` (**the attribution key for per-user/team cost reporting**), `bedrock.request.refusal_code`, `bedrock.request.retries`/`failover`, `bedrock.request.circuit.*`. Key `bedrock.gateway.policy` attributes: `bedrock.limit.name`/`definition_id` (group by `definition_id` when summing — a name can be renamed), `bedrock.limit.bucket` (a digest identifying which bucket, without revealing whose), `bedrock.limit.request_charge`/`used_after_request`/window timing.

Every SETTLED request gets a record; a REFUSED request gets one only if refused after the gateway read the model name (e.g. a limit refusal) — a refusal before that (auth failure, malformed body) has no record. `invocationDataDelivery` (per-destination, per-data-type `ENABLED`/`DISABLED`: `textData`/`imageData`/`embeddingData`/`videoData`/`audioData`) adds request/response BODIES as a `bedrock.gateway.invocation` record — off by default, so default records carry no prompt/completion content.

## CloudWatch metrics (namespace `AWS/Bedrock`, dimension `GatewayId` always present)

| Metric | Key extra dims | What |
| --- | --- | --- |
| `GatewayRequests` | `RequestedModel`, `Api` | Requests reaching the gateway |
| `GatewayRefusals` | `RefusalReason` | Policy refusals by reason (does NOT include `gateway_bucket_quota_exceeded`) |
| `GatewayLimitRefusals` | `LimitId` | Requests a limit refused |
| `GatewayLimitUtilization` | `LimitId` | % of tightest binding limit used, per admitted request |
| `GatewayInvocations`, `GatewayInvocationAttempts` | `TargetModelId`+`ProviderId`, `StatusCode` | Served requests / every attempt incl. retries, by status (`000` = no response / stream died) |
| `GatewayInvocationLatency`, `GatewayPreProcessingLatency`, `GatewayPostProcessingLatency`, `GatewayAuthenticationLatency` | — | Timing breakdown |
| `GatewayAuthentications` | `AuthorizerType` (`aws_iam`/`custom_jwt`), `StatusCode` | Sign-in outcomes |
| `GatewayInputTokenCount`/`OutputTokenCount`/`CacheReadInputTokenCount`/`CacheWriteInputTokenCount` | `TargetModelId`+`ProviderId` | Token usage |
| `GatewayFailovers`, `GatewayFailoverLatency` | — | Failover activity |
| `GatewayCircuitOpens`/`Closes`/`Skips`/`Probes`/`FailedProbes`/`BlockedOpens`, `GatewayTargetHealth` | — | Circuit breaker state (health metric: 1 closed, 0 open/half-open) |

**No dimension value ever comes from a caller** — all are your gateway ID, policy-defined names, or fixed values. To break cost down BY USER/TEAM, you need gateway logs, not metrics. Cross-account callers your gateway admits are counted in the OWNER's metrics.

## CloudTrail

- **Management events**: `CreateGateway`, `UpdateGateway`, `CreateGatewayPolicyVersion`, `UpdateGatewayLimitBalance`, `SimulateGatewayPolicy`, etc. — logged by default, use to audit who changed a policy or credited a balance.
- **Data events**: actual inference (`Messages`/`ChatCompletions`/`Responses`) on resource type `AWS::Bedrock::Gateway` — **NOT logged by default**, requires an advanced event selector for that resource type on your trail/event data store (same gap pattern as plain Bedrock/AgentCore — see `steering/security-policies.md`). IAM denials ARE recorded; a target REMOVED by target filtering (not an IAM denial) is NOT.

## Response headers summary

Every governed response: `x-amzn-gateway-arn`. Refusals add `x-amzn-gateway-refusal`. Limit-affected: the `x-amzn-gateway-limit-*` family (see `references/spend-and-rate-limits.md`). Retry/failover/circuit-breaker-affected: `x-amzn-gateway-provider`, `x-amzn-gateway-retries*`, `x-amzn-gateway-circuit`. Third-party: `x-amzn-gateway-provider-request-id`, pass-through `x-ratelimit-*`. All are CORS-exposed for browser clients.

## IAM

### Resource ARN
```
arn:${Partition}:bedrock:${Region}:${Account}:gateway/${GatewayId}
```
`GatewayId` = `gw_` + 20 chars. Policy versions have no ARN of their own — authorized on the gateway's ARN.

### Control plane actions (on `bedrock.<region>.amazonaws.com`)
`bedrock:CreateGateway`/`ListGateways` (resource `*`); `bedrock:GetGateway`/`UpdateGateway`/`DeleteGateway`/`CreateGatewayPolicyVersion`/`GetGatewayPolicyVersion`/`ListGatewayPolicyVersions`/`DeleteGatewayPolicyVersion`/`SimulateGatewayPolicy`/`UpdateGatewayLimitBalance`/`TagResource`/`UntagResource`/`ListTagsForResource` (resource: the gateway). **`UpdateGateway` also needs `iam:PassRole`** for every role a version names when activating/setting logging. **`CreateGatewayPolicyVersion` ALSO needs `bedrock:DeleteResourcePolicy`** on the gateway (a version replaces the resource-based policy) — a principal missing this gets a 403 naming that action specifically; grant it to any role that authors policy versions.

### Data plane actions (on `bedrock-runtime.<region>.amazonaws.com/gateway/...`)
`bedrock:InvokeModel` on the gateway AND every model the request could run on (foundation model + inference profile ARNs) — every inference call needs this. `bedrock:InvokeModelWithResponseStream` on each model, for streaming. `bedrock:ListGatewayModels` on the gateway, for model listing (separate from plain `ListFoundationModels` — grant independently). `bedrock:GetInvoke`/`DeleteInvoke` on the gateway + caller's default project, for Responses retrieval/deletion. `bedrock:CallWithBearerToken` (resource `*`) for API-key callers.

Evaluation order: caller's use of the gateway first, then EVERY model the request could run on, all at once — any one denial fails the whole request `403 access_denied` (never names what was denied).

### Condition keys (on `bedrock:InvokeModel` against the gateway, usable in both identity policies and the gateway's resource-based policy)
`bedrock:GatewayArn` (which gateway); `bedrock:UserModel` (exact name the caller sent — allow-list spellings or use `StringLike`, since one model has several valid spellings; to restrict what actually RUNS, scope the model's own ARN as the `Resource` instead); `bedrock:ServiceTier`; `bedrock:BearerTokenType` (`CUSTOM_JWT` for token callers); `aws:InboundJwtClaim/<claim>` (a verified JWT claim — list claims yield each value, use `ForAnyValue:` operators; only valid where `Resource` is the gateway's own ARN). Standard IAM global keys (`aws:PrincipalArn`/`PrincipalAccount`/`PrincipalOrgID`/`PrincipalTag/<key>`) also apply normally.

### Example identity policies

**Administrator** (full control-plane + `iam:PassRole` scoped to specific gateway-support roles with `iam:PassedToService: bedrock.amazonaws.com`).
**Read-only auditor**: `ListGateways`/`GetGateway`/`GetGatewayPolicyVersion`/`ListGatewayPolicyVersions`/`SimulateGatewayPolicy`/`ListTagsForResource` only.
**Limit operator**: `GetGateway`/`SimulateGatewayPolicy`/`UpdateGatewayLimitBalance` only, scoped to one gateway ARN — can unblock users without touching the policy.
**Application/developer (invoker)**: `bedrock:InvokeModel`+`ListGatewayModels` on the gateway ARN, PLUS `bedrock:InvokeModel`(`WithResponseStream`) scoped to the specific foundation-model and inference-profile ARNs you want reachable. Add `bedrock:CallWithBearerToken` if using API keys.

To force a team through the gateway (block direct Bedrock calls), deny `bedrock:InvokeModel` where `bedrock:GatewayArn` is absent/mismatched — **test with real clients first**, this also blocks any legitimate direct Bedrock Runtime usage.

### The gateway's resource-based policy (`gateway.resource_based_policy`, standard IAM JSON)

Evaluated on `bedrock:InvokeModel`/`ListGatewayModels`/`GetInvoke`/`DeleteInvoke` against the gateway's ARN:
- Same-account caller: admitted by EITHER its identity policy OR the resource policy.
- Cross-account caller: admitted only by BOTH.
- Token caller (`CUSTOM_JWT`): has no identity policy at all — admitted ONLY by the resource policy, which is why `CUSTOM_JWT` policies MUST include one.

Principals are converted to their unique ID at store time (like any IAM resource policy) — delete-and-recreate a principal and it stops being admitted until a new version re-stores it. Max 20,480 characters; a nonexistent principal is refused at creation.

**Share a gateway cross-account**: add an `Allow` statement naming the other account's root (or `"*"` + `aws:PrincipalOrgID` condition for org-wide), store+activate. The CALLING account still separately grants its own callers an identity policy naming the OWNER's gateway ARN plus the models (Bedrock models are authorized under the CALLING principal's own policies). To give each account its own limit bucket, add an `identity` label on `aws:PrincipalAccount` and group a limit by it. Owner pays for all usage. AWS Marketplace models need `gateway.owner_role_arn` set if you want the gateway to auto-subscribe the owner on a cross-account caller's behalf. **Not available via AWS RAM or Organizations grants** — resource-policy only.

### Roles you pass to a gateway

| Role | Named in | Trust | Needs |
| --- | --- | --- | --- |
| Token caller role | `authorizers[0].role_arn` (`CUSTOM_JWT`) | `bedrock.amazonaws.com` | `InvokeModel`(`WithResponseStream`) on the models token callers use |
| Log delivery role | `loggingConfig` destination `roleArn` | Bedrock's gateway service principal | Write to the destination (e.g. `s3:PutObject`) |
| Provider key role | third-party `credential_provider.role_arn` | Bedrock's gateway service principal | `secretsmanager:GetSecretValue` on that provider's secret |
| Marketplace subscription role | `gateway.owner_role_arn` | Bedrock's gateway service principal | AWS Marketplace subscribe, scoped by `aws-marketplace:ProductId` |

Activating a version checks `iam:PassRole` for every role it names (creating a version does NOT — so a version can be stored by someone who can't activate it). Scope each trust policy with `aws:SourceAccount`/`aws:SourceArn` to the gateway; provider-key and Marketplace roles also get `sts:ExternalId` = the gateway ARN and a `sts:RoleSessionName` prefixed `BedrockGatewayEndpoint-`/`BedrockGatewayOwner-` respectively — condition on those too if useful.

### Network

Gateway path is public-endpoint only — no PrivateLink/VPC endpoint, no FIPS endpoint, for either the control plane or the gateway path.
