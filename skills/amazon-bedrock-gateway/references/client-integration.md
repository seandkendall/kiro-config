# Client Integration: curl, SDKs, Claude Code, Codex

> Preview service. See `SKILL.md`'s source/status note.

## Endpoint and supported paths

Always `https://bedrock-runtime.<region>.amazonaws.com/gateway/<gatewayId>/<namespace>/...`, same Region as the gateway. `<namespace>` is `openai` or `anthropic`. **Only a request whose URL path names a gateway is governed** — sending an `x-amzn-gateway-arn` *request* header does nothing (that header only appears on *responses*); calling `bedrock-mantle.<region>.api.aws` or any other Bedrock Runtime route bypasses every gateway, even with gateway-looking headers attached.

| API | Method + path | Notes |
| --- | --- | --- |
| Responses | `POST .../openai/v1/responses` | |
| Chat Completions | `POST .../openai/v1/chat/completions` | |
| Messages | `POST .../anthropic/v1/messages` | Send `anthropic-version` header |
| Model list (OpenAI shape) | `GET .../openai/v1/models` | add `client_version` query param for the Codex catalog shape |
| Model list (Anthropic shape) | `GET .../anthropic/v1/models` | includes `display_name`/`max_input_tokens`/`max_tokens` |
| Retrieve/delete a stored response | `GET`/`DELETE .../openai/v1/responses/{response_id}` | |

**Any other path is refused `400`** — no `count_tokens`, no single-model lookup, no embeddings/image generation, no `responses/compact` through a gateway. Streaming (`"stream": true`) works on all three inference APIs, server-sent events in the provider's own shape. **Not supported**: `"background": true` on Responses; application inference profile ARNs (system inference profiles only).

Bodies are NOT reshaped — exactly the format of the API you called, with one exception: an Anthropic `anthropic-beta: advanced-tool-use-2025-11-20` header gets translated to Bedrock's own `tool-search-tool-2025-10-19` beta when a Bedrock model serves the request.

## Naming the model

Send one of: an **alias** the policy defines; a **system inference profile ID** (e.g. `us.anthropic.claude-haiku-4-5` or its ARN) if passthrough is on; a **third-party model name** the policy declares, if passthrough is on. **Never a bare Bedrock model ID** (`anthropic.claude-haiku-4-5`) unless an alias of that exact name exists — refused `400 gateway_model_not_served`. List `GET .../v1/models` to see exactly what you (as this caller) can send; it's per-caller and excludes anything target filtering removed.

## curl (SigV4)

```bash
RT=https://bedrock-runtime.us-east-1.amazonaws.com
GW=gw_EXAMPLE1234567890abcd
sig() { curl -sS -i --aws-sigv4 "aws:amz:us-east-1:bedrock" \
  --user "$AWS_ACCESS_KEY_ID:$AWS_SECRET_ACCESS_KEY" -H "x-amz-security-token: $AWS_SESSION_TOKEN" \
  -H "content-type: application/json" "$@"; }

sig -X POST "$RT/gateway/$GW/openai/v1/responses" --data-binary '{"model":"us.openai.gpt-oss-120b","input":"Say hello."}'
sig -X POST "$RT/gateway/$GW/openai/v1/chat/completions" --data-binary '{"model":"us.openai.gpt-oss-120b","messages":[{"role":"user","content":"Say hello."}]}'
sig -X POST "$RT/gateway/$GW/anthropic/v1/messages" -H "anthropic-version: 2023-06-01" \
  --data-binary '{"model":"us.anthropic.claude-haiku-4-5","max_tokens":64,"messages":[{"role":"user","content":"Say hello."}]}'
```
Use `--data-binary`, not `-d`/`--data`, so curl signs the body exactly as sent.

## Python (boto3 SigV4, no SDK)

```python
import json, boto3, requests
from botocore.auth import SigV4Auth
from botocore.awsrequest import AWSRequest

region = "us-east-1"
url = f"https://bedrock-runtime.{region}.amazonaws.com/gateway/gw_EXAMPLE1234567890abcd/anthropic/v1/messages"
body = json.dumps({"model": "us.anthropic.claude-haiku-4-5", "max_tokens": 64,
                    "messages": [{"role": "user", "content": "Say hello."}]})
headers = {"content-type": "application/json", "anthropic-version": "2023-06-01"}
request = AWSRequest(method="POST", url=url, data=body, headers=headers)
SigV4Auth(boto3.Session().get_credentials(), "bedrock", region).add_auth(request)
response = requests.post(url, data=body, headers=dict(request.headers))
print(response.status_code, response.json())
print({k: v for k, v in response.headers.items() if k.lower().startswith("x-amzn-gateway")})
```

## OpenAI / Anthropic SDKs with a Bedrock API key

```python
from openai import OpenAI
client = OpenAI(base_url="https://bedrock-runtime.us-east-1.amazonaws.com/gateway/gw_.../openai/v1",
                 api_key="<Bedrock API key>")
print(client.responses.create(model="us.openai.gpt-oss-120b", input="Say hello.").output_text)
```
```python
import anthropic
client = anthropic.Anthropic(base_url="https://bedrock-runtime.us-east-1.amazonaws.com/gateway/gw_.../anthropic",
                              api_key="<Bedrock API key>")  # SDK appends /v1/messages itself
with client.messages.stream(model="us.anthropic.claude-haiku-4-5", max_tokens=256,
                             messages=[{"role": "user", "content": "Say hello."}]) as stream:
    for text in stream.text_stream: print(text, end="")
```
For a `CUSTOM_JWT` gateway, pass your IdP token as the "key" instead (`api_key` for OpenAI SDK, `auth_token` for Anthropic SDK — the Anthropic SDK sends it as `Authorization: Bearer`).

## Claude Code

Prerequisites: authorizer accepts a Bedrock API key or an IdP token; caller has `InvokeModel`+`ListGatewayModels` on the gateway and `InvokeModel` on the models; the policy defines Claude-matching aliases or has passthrough on (Claude Code only shows model IDs containing `claude`/`anthropic`).

`.claude/settings.json` (project) or `~/.claude/settings.json`:
```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://bedrock-runtime.us-east-1.amazonaws.com/gateway/gw_.../anthropic",
    "ANTHROPIC_AUTH_TOKEN": "<Bedrock API key>",
    "ANTHROPIC_MODEL": "us.anthropic.claude-sonnet-4-5",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "us.anthropic.claude-opus-4-7",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "us.anthropic.claude-sonnet-4-5",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "us.anthropic.claude-haiku-4-5",
    "CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY": "1",
    "CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS": "1"
  }
}
```

**Must-do's, every one of them a real failure mode if skipped**: set ALL FOUR model variables (Claude Code sends some requests, incl. background ones, on its hardcoded defaults — its built-in bare model IDs get refused `gateway_model_not_served` if you don't override them); set `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` (otherwise it sends `anthropic-beta` values Bedrock models reject `400`); never set any `CLAUDE_CODE_USE_BEDROCK`/`CLAUDE_CODE_USE_*` var (Bedrock mode calls `InvokeModel` directly, bypassing the gateway entirely); never ALSO set `ANTHROPIC_API_KEY` (two credentials → `401`; run `/logout` to clear a stored Anthropic Console key). For `CUSTOM_JWT`, use an `apiKeyHelper` script printing a fresh IdP token instead of a static key, with `CLAUDE_CODE_API_KEY_HELPER_TTL_MS` shorter than the token's real lifetime (the helper's value satisfies both `Authorization` and `x-api-key` as one credential). Model list is cached at `~/.claude/cache/gateway-models.json` — delete it after an admin changes the policy. Limit refusals show as Claude Code's own rate-limit error; a long `retry-after` for a daily cap is expected, not a bug.

## Codex (0.166.0+)

`~/.codex/config.toml` (top-level `model`/`model_provider` keys MUST come before the first `[table]`):
```toml
model = "<a model name the gateway lists>"
model_provider = "bedrock-gateway"

[model_providers.bedrock-gateway]
name = "Amazon Bedrock Gateway"
base_url = "https://bedrock-runtime.us-east-1.amazonaws.com/gateway/gw_.../openai/v1"
model_catalog_url = "https://bedrock-runtime.us-east-1.amazonaws.com/gateway/gw_.../openai/v1/models"
wire_api = "responses"
requires_openai_auth = false
env_key = "BEDROCK_API_KEY"
http_headers = { "x-amzn-mantle-client-agent" = "codex" }
```
```bash
export BEDROCK_API_KEY=<key>
codex
```

Gotchas: don't use a reserved provider ID (`openai`/`amazon-bedrock`/`ollama`); use `env_key` OR an `[auth]` command, never both, and never add `x-api-key` to `http_headers` (two credentials); for short-lived Bedrock API keys, use an `[auth]` command with `refresh_interval_ms` instead of a static `env_key`; set `web_search = "disabled"` (hosted tools don't run on third-party endpoint targets); remove any `model_catalog_json` override, which hides the gateway's real catalog; the model picker only lists models with a Codex catalog entry (others, incl. Claude models, still WORK if you type them, just aren't pickable); catalog changes surface within ~5 minutes. The `x-amzn-mantle-client-agent: codex` header makes the gateway report its binding limit in `x-codex-primary-*` headers Codex itself understands, so Codex shows its native usage-limit UI.
