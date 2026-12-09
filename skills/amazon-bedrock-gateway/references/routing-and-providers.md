# Routing: Providers, Third-Party Endpoints, Weighted Splits, Rate Cards

> Preview service. See `SKILL.md`'s source/status note.

## How a request gets routed

1. **Resolve the name** the caller sent to one model (an alias, a Bedrock system inference profile ID, or a third-party endpoint's model).
2. **Find candidates** — every declared provider serving that model, minus whatever `target_filtering` removes for this caller (see `references/policy-authoring.md`).
3. **Order candidates** — declaration order in `resource_providers`, unless a `weighted` rule reorders by weight.
4. **Check limits** — send to the first candidate with room; a full candidate is skipped for the next.

A request always runs on the model it resolved to — routing/retries/failover/circuit breakers only ever change the **provider**, never the model. To change the model for everyone, repoint an alias instead (new policy version).

## Declaring providers (`models.resource_providers`)

1-8 providers, each a unique lowercase-`id`. Two kinds:

### Bedrock (`type: "connector"`, `connector_id: "bedrock-runtime"`)

Served only through **system (cross-Region) inference profiles**, never a single Region. Each Bedrock provider declares a `geo` — a geography, not a Region: `amer`, `apac`, `au`, `ca`, `eu`, `global`, `in`, `jp`, `us`, `us-gov`.

```json
{ "provider_id": "bedrock-us", "type": "connector", "connector_id": "bedrock-runtime", "geo": "us" }
```

You can declare several, but each needs a different `geo`. A policy with no Bedrock provider serves no Bedrock models. Traffic counts against your account's cross-Region inference quotas.

### Third-party (`type: "custom"`) — Responses API only

An HTTPS endpoint you bring (OpenAI, Azure OpenAI, Groq, Fireworks, Databricks, OpenRouter, etc.), called with an API key kept in Secrets Manager.

```json
{
  "provider_id": "openai", "type": "custom",
  "endpoint": "https://api.openai.com/v1/responses",
  "endpoint_options": { "store": "force_false" },
  "credential_provider": {
    "credential_provider_type": "API_KEY",
    "api_key_credential_provider": {
      "provider_arn": "arn:aws:secretsmanager:...:secret:gateway/openai-key-AbCdEf",
      "role_arn": "arn:aws:iam::ACCOUNT:role/GatewayEndpointKeyReader"
    }
  },
  "operations": [{ "api": "responses", "models": [
    { "model": "gpt-5.4-mini", "max_output_tokens": 4096, "rate_card_ref": { "id": "rc_..." } }
  ]}]
}
```

Key fields: `endpoint` (full URL incl. path, `https://`, public DNS, no userinfo/query/fragment, ≤512 bytes); `credential_provider` (`API_KEY` type only; role + secret must be in the gateway's account); `operations` (exactly one, `api: "responses"` — no other API is supported for third-party); each model needs `model` (the name callers send), `rate_card_ref` (required — see "Pricing" below), `max_output_tokens` (required, 1 to 1,048,576); optional `endpoint_model` (the real string sent to the provider when it differs, e.g. caller sends `groq-gpt-oss-20b`, gateway sends Groq `openai/gpt-oss-20b`), `max_input_tokens` (reported only, not enforced), `omit` (strip fields the endpoint rejects: `parallel_tool_calls`, `reasoning`, `reasoning.summary`, `reasoning.generate_summary`, `include`, `prompt_cache_key`, `safety_identifier`, `metadata`, `truncation`, `top_logprobs`, `stream_options`, `service_tier`).

**What third-party endpoints DON'T support**: Messages/Chat Completions (Responses only); stateful requests (`store: true` or `previous_response_id` run only on Bedrock, refused `400` if no Bedrock provider serves the model); private connectivity (public HTTPS:443 only); hosted tools like `web_search` (the endpoint's own checks reject them — turn off `web_search` for Codex against a gateway with endpoint targets).

### Setting up a third-party endpoint, step by step

1. Store the key in Secrets Manager as JSON with the header name the endpoint expects (`authorization`, `api-key`, or `x-api-key` — never a bare key string). OpenAI/Groq/Fireworks/Databricks/OpenRouter: `{"authorization": "Bearer <key>"}`. Azure OpenAI: `{"api-key": "<key>"}`.
2. Create a role Bedrock assumes to read it: trust `bedrock-mantle.amazonaws.com`, condition `sts:ExternalId` = the gateway's ARN, `sts:RoleSessionName` like `BedrockGatewayEndpoint-*`; permissions `secretsmanager:GetSecretValue` on the secret (+ `kms:Decrypt` with a `kms:ViaService` condition if customer-managed key). The gateway caches the key ~10 minutes; one role can serve several gateways by listing each ARN in `sts:ExternalId`.
3. Get a rate card from your AWS account team (see Pricing below — not self-service via public API as of this preview).
4. Add the provider, create+activate a policy version (activator needs `iam:PassRole` on the key role).
5. Grant callers `bedrock:InvokeModel` on `arn:aws:bedrock:<region>:aws:external/inference` (narrow with `bedrock:ExternalEndpoint`/`bedrock:ExternalModelId` conditions — see `references/monitoring-and-iam.md`).

## Weighted traffic splitting

```json
"routing": [{
  "id": "split-bedrock-openai", "type": "weighted",
  "weights": [{ "provider": "bedrock-us", "weight": 90 }, { "provider": "openai", "weight": 10 }]
}]
```

- Weights are relative whole numbers ≥1; a provider's share = its weight ÷ total weight of providers serving the requested model. Providers not named follow the weighted ones in declaration order.
- **Only applies where the resolved model has multiple providers** — e.g. define one alias that both a Bedrock provider and an endpoint serve.
- **Best-effort, sticky.** The gateway keeps a caller+conversation-prefix on the same provider for cache hits/conversation continuity, so the measured split can drift from the configured weights, especially with few callers or long conversations.
- A full provider (no limit room) or an open circuit breaker overrides the split.
- At most one Bedrock provider per weighted rule (to fall back between Bedrock geographies, use `failover` instead — `references/reliability.md`).
- At most **one** `weighted` rule can be activated in a policy.
- A request continuing a stored Responses conversation (`previous_response_id`) is never weighted.

## Requests naming an inference profile directly

A request for `global.anthropic.claude-haiku-4-5` (passthrough on) runs through exactly that profile: it is NOT weighted, retried, failed over, or moved by a circuit breaker — only Bedrock's own cross-Region inference provides any failover for it. If a declared provider has that geo, the request counts as that provider for filtering/limits; otherwise it counts as no declared provider, and only `"provider": "*"` selectors (or no provider selector) reach it — declare a provider for every geo you want its own rules for.

## Pricing third-party traffic (rate cards)

The gateway prices Bedrock usage at Bedrock's own published rates automatically. For third-party models it has no visibility into the provider's pricing, so you supply a **rate card**: USD per million tokens, `input`/`output` required, `cached_input`/`cache_write` optional (defaults to the `input` rate if omitted).

- Feeds spend limits ONLY — the provider still bills you directly; the rate card doesn't change what you actually pay them.
- Each third-party model names its card via `rate_card_ref.id`; a policy can reference up to 8 distinct cards total.
- Activation fails if a referenced card doesn't exist; warns if a card doesn't price every model that names it.
- A card's own version updates reach gateways with live traffic within ~30 seconds.
- **Rate cards aren't self-service via the public API in this preview** — contact your AWS account team to have one created.

## Example: Bedrock + third-party behind one alias, 80/20 split, $50/day/provider cap

See `SKILL.md`'s Quick Start pattern and extend with a `custom` provider entry plus a matching `weighted` routing rule and a `group_by: ["provider"]` limit — full worked example lives in the source doc's "Example: Bedrock and a third-party endpoint behind one alias" section; reconstruct it by combining the provider-declaration block above with the limit pattern in `references/spend-and-rate-limits.md` and the weighted-rule block above. Always `SimulateGatewayPolicy` a multi-provider policy like this before activating.
