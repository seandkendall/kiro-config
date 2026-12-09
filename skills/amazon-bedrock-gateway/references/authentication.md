# Authentication: Authorizers and Identity Labels

> Preview service. See `SKILL.md`'s source/status note.

A policy has **exactly one** authorizer (`gateway.authorizers`, a one-element list). `LAMBDA` authorizers exist in the schema but are never available — a policy naming one is refused.

## Choosing an authorizer

| Type | Callers present | Use when |
| --- | --- | --- |
| `AWS_IAM` | SigV4-signed requests, Bedrock API keys, or both (`credential_types: ["sigv4", "api_key"]`) | Callers already have AWS credentials (IAM roles, IAM Identity Center, Bedrock API keys) |
| `CUSTOM_JWT` | An OAuth2 access token (JWT) from your own IdP (Entra ID, Okta, Ping, Cognito) | Users sign in via a corporate IdP and have no AWS credentials of their own |

Both authorizer types are reached only over the public endpoint — no PrivateLink/VPC endpoint, no FIPS endpoint.

Each request must carry **exactly one** credential of a type the authorizer accepts, or it's refused `401` naming what IS accepted. Sending two different credentials (e.g. `Authorization` and a different `x-api-key`) is refused `401` "Send one credential" — **except** when both carry the identical value, which is exactly how Claude Code's `apiKeyHelper` sends a key; that case is accepted as one credential.

## Identity labels

Every authorizer declares `identity: [{ "label": "...", "key": "..." }]` — up to 5 entries. Elsewhere in the policy, refer to a label as `identity.<label>`.

```json
"identity": [
  { "label": "caller_id", "key": "aws:PrincipalArn" },
  { "label": "team",      "key": "aws:PrincipalTag/team" }
]
```

- Label names: start with a letter, then letters/digits/`_` only. No name is reserved — `caller_id` is just convention.
- `identity: []` is valid (declare none).
- **If you declare a label, EVERY caller must have a value for it, or they're refused `403 gateway_identity_claim_missing`** — whether or not any rule actually uses the label. This is deliberate: it stops a caller from dodging a per-label limit by presenting a credential that happens to lack the attribute. Only declare labels every real caller actually has (e.g. don't map `team` to a role tag if some roles aren't tagged).
- A label value that's >512 bytes, has a control character, or has leading/trailing spaces is refused `400 validation_error` (the error names the label, never the value).
- A label holds ONE value. A multi-valued claim (e.g. a `groups` array) can't be mapped to a label — see "Admit by group" below instead.

## `AWS_IAM` authorizer

```json
{
  "type": "AWS_IAM",
  "credential_types": ["sigv4", "api_key"],
  "identity": [
    { "label": "caller_id",  "key": "aws:PrincipalArn" },
    { "label": "session_id", "key": "aws:userid" },
    { "label": "team",       "key": "aws:PrincipalTag/team" }
  ]
}
```

IAM keys allowed (exact spelling required):

| Key | Value |
| --- | --- |
| `aws:PrincipalArn` | The principal's ARN. For a role session this is the **role's own ARN** (including path), NOT the `assumed-role` session ARN — every session of one role shares this value. |
| `aws:userid` | For a role session, `<role-id>:<session-name>` — unique per session. For a user, the user's unique ID. |
| `aws:PrincipalAccount` | Caller's AWS account ID. |
| `aws:PrincipalOrgID` | Caller's AWS Organizations ID (absent if the account isn't in an org). |
| `aws:PrincipalTag/<key>` | Value of IAM tag `<key>` on the calling role/user. |
| `aws:SourceIdentity` | Source identity set at role-assumption time (absent if not set). |

Pick the key by how callers sign in: one role per app/user → `aws:PrincipalArn`; many users share one role (e.g. IAM Identity Center permission sets) → `aws:userid` (includes session name) or `aws:SourceIdentity`; group by cost center/team → tag the roles, use `aws:PrincipalTag/<key>`.

**SigV4**: sign for service `bedrock` (not `bedrock-runtime`, not `bedrock-mantle`) and the endpoint's own Region.

**Bedrock API key** (`api_key` in `credential_types`): send `Authorization: Bearer <key>` or `x-api-key: <key>`. The principal behind the key needs `bedrock:CallWithBearerToken`; an SCP/identity-policy deny on bearer tokens blocks API-key callers entirely.

## `CUSTOM_JWT` authorizer

Only available in Regions where Bedrock AgentCore Identity is available. Token callers have no AWS identity of their own — after verification they act as a **session of an IAM role you name** (`role_arn`); that role's permissions decide which models they can run, and the gateway owner's account is billed.

Setup, in order:
1. Register an app in your IdP; have it put the value you want as a label into a **top-level** token claim (nested claims can't be read — see "JWT claims" below).
2. Create an IAM role trusted only for this gateway (`bedrock.amazonaws.com` principal, condition on `aws:SourceAccount`/`aws:SourceArn` scoped to the gateway's ARN), with permissions for `bedrock:InvokeModel`(`WithResponseStream`) on the models token callers may use.
3. Write the authorizer AND a `resource_based_policy` — **a `CUSTOM_JWT` policy must include a resource-based policy, or no token caller is ever admitted** (token callers have no identity policy of their own to fall back on).

```json
"authorizers": [{
  "type": "CUSTOM_JWT",
  "custom_jwt_authorizer": {
    "discovery_url": "https://example.okta.com/oauth2/default/.well-known/openid-configuration",
    "allowed_audience": ["api://bedrock-gateway"],
    "allowed_scopes": ["bedrock.invoke"]
  },
  "identity": [{ "label": "caller_id", "key": "$.jwt.uid" }],
  "role_arn": "arn:aws:iam::ACCOUNT:role/GatewayTokenCallers"
}]
```

`custom_jwt_authorizer` fields: `discovery_url` (required, `https://`, path must contain `/.well-known/openid-configuration` or `/.well-known/oauth-authorization-server`, must be internet-reachable — private IdP endpoints aren't supported); `allowed_audience` and/or `allowed_clients` (at least one required — token must match whichever are set); `allowed_scopes` (optional); `custom_claims` (optional, see below); `advertised_scope_mapping` (optional).

**Provider quirks**: Okta/Entra ID tokens don't carry `client_id`, so use `allowed_audience`, not `allowed_clients` (add a `custom_claims` rule on `cid`/`azp`/`appid` to restrict to one app). Cognito tokens only carry `aud` if the app requests a resource binding — otherwise use `allowed_clients`.

### Claim rules (`custom_claims`)

```json
"custom_claims": [{
  "inbound_token_claim_name": "groups",
  "inbound_token_claim_value_type": "STRING_ARRAY",
  "authorizing_claim_match_value": {
    "claim_match_operator": "CONTAINS_ANY",
    "claim_match_value": { "match_value_string_list": ["bedrock-users", "bedrock-admins"] }
  }
}]
```
Every rule must be satisfied. `claim_match_operator`: `EQUALS`/`CONTAINS`/`CONTAINS_ANY`. One claim per rule.

### JWT claims you can map to a label

Key form: `$.jwt.<claim>` — reads exactly one **top-level** claim by literal name (a dot in the name is literal, not a path; `$.jwt.address.country` looks for a claim named exactly `address.country`). Nest-and-flatten at your IdP if you need something buried.

- **Refused outright** (credential/key material): `_claim_sources`, `_claim_names`, `cnf`, `sub_jwk`, `at_hash`, `c_hash`, `s_hash`, `access_token`, `refresh_token`, `id_token`, `client_secret`, `password`, `code`, `aio`, `rh`.
- **Warns — new value every token** (every bucket starts empty forever): `jti`, `uti`, `origin_jti`, `event_id`, `nonce`, `iat`, `nbf`, `exp`, `auth_time`.
- **Warns — same value for everyone**: `iss`.
- **Warns — personal data** (label values land in gateway logs): `email`, `email_verified`, `name`, `given_name`, `family_name`, `middle_name`, `nickname`, `preferred_username`, `upn`, `unique_name`, `phone_number`, `address`, `birthdate`, `ipaddr`. Use an opaque ID claim instead where you don't want PII logged.

If no limit is grouped by an `identity.<label>` key in a `CUSTOM_JWT` policy, the version is accepted but warns that every token caller shares one set of balances.

### Admit token callers by group

A label can't hold a list, so you can't key access rules/limits on a multi-valued `groups` claim directly. Two options instead:
- A `custom_claims` rule with `CONTAINS_ANY` on the groups claim (tokens without a listed group refused `403 insufficient_scope`), or
- A condition on `aws:InboundJwtClaim/<claim>` in the gateway's `resource_based_policy`:
  ```json
  { "Effect": "Allow", "Principal": "*", "Action": ["bedrock:InvokeModel", "bedrock:ListGatewayModels"],
    "Resource": "arn:aws:bedrock:...:gateway/...",
    "Condition": { "ForAnyValue:StringEquals": { "aws:InboundJwtClaim/groups": "bedrock-users" } } }
  ```

### Token error reference

| Status | Code | Meaning |
| --- | --- | --- |
| 401 | `invalid_token` | Malformed/expired/wrong issuer or audience/bad signature. Carries `WWW-Authenticate: Bearer`. |
| 403 | `insufficient_scope` | Genuine token, missing an allowed scope or failing a claim rule. |
| 403 | `access_denied` | Resource-based policy doesn't admit the caller, or Bedrock couldn't assume `role_arn`. |
| 403 | `gateway_identity_claim_missing` | Token lacks a claim a declared label reads. |

## Test before activating

Use `SimulateGatewayPolicy` with `caller.credentialType` set to `SIGV4`/`API_KEY`/`JWT` and the raw attributes/claims a real caller would present — it echoes them back through label resolution without checking that a real credential would actually produce them (e.g. for IAM, remember `aws:PrincipalArn` is the role ARN, not the session ARN).
