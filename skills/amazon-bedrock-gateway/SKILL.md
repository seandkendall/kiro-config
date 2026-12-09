---
name: amazon-bedrock-gateway
description: Governs Amazon Bedrock model inference centrally — spend/rate limits, model access control, routing/failover across Bedrock and third-party endpoints, and audit logging — through the NEW Amazon Bedrock Gateway (preview, not yet publicly documented as of authoring). Use when a user wants to cap LLM spend per team/user, give callers a curated model catalog (aliases) without code changes, fail over between model providers, or audit who called which model. NOT the same service as Amazon Bedrock AgentCore Gateway (tool-calling/MCP for agents) — see Disambiguation below before using either.
version: 1
metadata:
  service: [bedrock, bedrock-runtime]
  task: [design, deploy, debug, optimize]
  persona: [architect, developer, devops, security]
  workload: [generative-ai, cost-governance, multi-tenant]
---

**IMPORTANT — source and status**: Amazon Bedrock Gateway is a **preview** AWS service. As of when this skill was authored (December 2026), it is **not yet publicly documented** on docs.aws.amazon.com — this skill is built from an advance internal copy of AWS's own "Govern inference with Amazon Bedrock Gateway" doc set, not from a live, publicly fetchable source. Treat every field name, limit, and behavior here as accurate to that preview snapshot, but **re-verify against the live AWS docs (via `aws-mcp-server`'s `search_documentation`/`retrieve_skill`) once the service is GA or its docs go public** — preview services are explicitly subject to change, and this skill will not auto-update the way a skill sourced from live docs would.

## Table of Contents

- Disambiguation: Bedrock Gateway vs AgentCore Gateway
- Overview and When to Use It
- Core Concepts
- Policy Lifecycle (write → validate → simulate → activate)
- Quick Start
- Decision Framework
- Common Workflows (references index)
- Critical Warnings
- Troubleshooting Quick Reference
- Related Skills

## Disambiguation: Bedrock Gateway vs AgentCore Gateway

**These are two different AWS products that happen to share the word "Gateway." Do not conflate them.**

| | **Amazon Bedrock Gateway** (this skill) | **Amazon Bedrock AgentCore Gateway** |
| --- | --- | --- |
| Status | Preview, announced re:Invent 2026 | GA |
| What it governs | Model **inference calls** (chat/completions/responses) | **Tool calls** an agent makes (MCP targets, Lambda, APIs) |
| Endpoint | `bedrock-runtime.<region>.amazonaws.com/gateway/<gatewayId>/...` | AgentCore's own Gateway endpoint |
| Policy language | Its own JSON policy document (`schema_version: 1`, `gateway`/`models` fields) | Cedar/Dogwood (`permit`/`forbid`) |
| Typical caller | Claude Code, Codex, a chat app, any OpenAI/Anthropic-SDK client | An AI agent's own tool-calling loop |
| Reference in this repo | This skill | `skills/amazon-bedrock/references/agentcore-gateway.md`, the `ai-builder`/`greenlight` agents |

If a request is about capping what models a team can call or how much they can spend, it's **Bedrock Gateway** (this skill). If it's about what tools/APIs an agent is allowed to invoke, it's **AgentCore Gateway** — route there instead. When in doubt, ask which one the user means rather than guessing; the word "gateway" alone is ambiguous as of this writing.

## Overview and When to Use It

Amazon Bedrock Gateway lets a central team govern the model requests that applications and users send to Amazon Bedrock, from one place, without changing each calling application. You create a gateway resource, write a **policy** that says who can call it, which models they can reach, how much they can spend, and how requests are routed, then point applications at the gateway's URL instead of Bedrock Runtime directly.

Use it when you want:

- **Spend/rate caps** per IAM role, per role session, per team (via a tag), per OIDC user, or shared across everyone — in dollars or requests, over a minute/hour/day/week/month or a custom window.
- **A curated model catalog** — define aliases like `claude-latest` or `claude-eng-default` that callers use instead of a real model ID, so you can repoint the alias to a new model in a new policy version with zero client code changes.
- **Routing and reliability** — split traffic by weight across Bedrock and third-party endpoints (OpenAI, Azure OpenAI, Groq, Fireworks, etc.), retry a provider's transient failures, fail over to a backup provider, or open a circuit breaker on a sick provider.
- **Visibility** — every response carries `x-amzn-gateway-*` headers showing which gateway governed it and how much of the binding limit remains; optionally deliver full per-request records to S3 or an OTLP endpoint for cost attribution by user/team.

Don't reach for it when the user just wants to call a Bedrock model directly from their own app with no cross-team governance need — that's plain Converse API / `InvokeModel`, covered by `skills/amazon-bedrock/references/model-invocation.md`. Bedrock Gateway is an added governance layer in front of Bedrock Runtime, not a replacement for it, and **creating a gateway never affects existing direct Bedrock traffic** — there's no default gateway, and only requests whose URL path explicitly names a gateway ID are governed.

## Core Concepts

- **Gateway**: a regional Bedrock resource (`gw_<20 chars>`, ARN `arn:aws:bedrock:<region>:<account>:gateway/<gatewayId>`). Managed on the control plane (`bedrock.<region>.amazonaws.com`). A gateway with no active policy version serves nothing.
- **Policy document**: one JSON object (`schema_version: 1`, top-level `gateway` and `models` fields) that states everything the gateway enforces. Every object in the language is **closed** — an unrecognized or misspelled field is a hard error, not silently ignored.
- **Policy version**: an immutable, numbered (`"1"`, `"2"`, ...) stored copy of a document. Creating a version does NOT change enforcement — only activating it does.
- **Active version**: the one version a gateway enforces, set via `UpdateGateway`'s `activePolicyVersion`. New gateways have none.
- **Authorizer**: exactly one per policy — `AWS_IAM` (SigV4 and/or Bedrock API keys) or `CUSTOM_JWT` (your own OIDC IdP). Decides what credential callers present.
- **Identity label**: a name (e.g. `caller_id`, `team`) you map to a caller attribute (e.g. `aws:PrincipalArn`, `aws:PrincipalTag/team`, or a JWT claim). Everything else in the policy that needs to distinguish callers refers to `identity.<label>`.
- **Provider**: where requests are sent — a `bedrock-runtime` connector (declares a `geo` like `us`/`eu`/`global`, serving Bedrock models through a cross-Region inference profile) or a `custom` third-party HTTPS endpoint you bring.
- **Limit**: a spend (USD) or rate (requests) cap, with its own running balance ("bucket") per distinct value of what it's grouped by.

Full field-by-field schema: `references/policy-authoring.md`.

## Policy Lifecycle

```
write policy.json → dry-run validate (CreateGatewayPolicyVersion, dryRun:true)
                  → (optional) SimulateGatewayPolicy against sample requests
                  → CreateGatewayPolicyVersion (real) → poll until status READY
                  → UpdateGateway { activePolicyVersion } → enforced within ~60s
                  → roll back by activating an earlier READY version (no separate rollback op)
```

**Always dry-run and simulate before activating.** A dry run returns HTTP 202 whether or not the policy is valid — check the `errors` array, never the status code. Simulation (`SimulateGatewayPolicy`) runs up to 10 sample requests against a draft, a stored version, or the live active policy, and reports routing/filtering/limit decisions without spending anything or calling a model. Full procedure: `references/policy-authoring.md`.

## Quick Start

Minimal policy: one IAM authorizer labeling callers by role session, one Bedrock `us`-geo provider with passthrough on, one $10/day-per-session limit.

```json
{
  "schema_version": 1,
  "gateway": {
    "authorizers": [{
      "type": "AWS_IAM",
      "credential_types": ["sigv4"],
      "identity": [
        { "label": "caller_id", "key": "aws:PrincipalArn" },
        { "label": "session_id", "key": "aws:userid" }
      ]
    }]
  },
  "models": {
    "resource_providers": [
      { "provider_id": "bedrock-us", "type": "connector", "connector_id": "bedrock-runtime", "geo": "us" }
    ],
    "user_models": { "allow_provider_model_passthrough": true, "model_groups": [] },
    "limits": [{
      "id": "per-session-daily",
      "group_by": ["identity.session_id"],
      "entries": [{ "spend": [{ "amount": "10", "unit": "USD", "period": "day" }] }]
    }]
  }
}
```

Send a request through it (Anthropic Messages shape, naming the **inference profile**, never a bare model ID):

```bash
curl -sS --aws-sigv4 "aws:amz:us-east-1:bedrock" \
  --user "$AWS_ACCESS_KEY_ID:$AWS_SECRET_ACCESS_KEY" -H "x-amz-security-token: $AWS_SESSION_TOKEN" \
  -X POST "https://bedrock-runtime.us-east-1.amazonaws.com/gateway/$GW/anthropic/v1/messages" \
  -H 'content-type: application/json' -H 'anthropic-version: 2023-06-01' \
  --data-binary '{"model":"us.anthropic.claude-haiku-4-5","max_tokens":64,"messages":[{"role":"user","content":"hello"}]}'
```

Full walkthrough including IAM setup and cleanup: `references/policy-authoring.md` → "Getting started tutorial".

## Decision Framework

| User wants... | Reach for |
| --- | --- |
| A team's/user's monthly Bedrock dollar cap enforced server-side, before the model runs | Bedrock Gateway spend limit (`references/spend-and-rate-limits.md`) |
| To swap models for every caller with zero app redeploys | A Bedrock Gateway alias (`references/policy-authoring.md`) |
| Fallback to another provider/region when one is down | A Bedrock Gateway `failover` or `circuit_breaker` routing rule (`references/reliability.md`) |
| Per-user/team cost attribution without building a tracking Lambda | Bedrock Gateway logs to S3/OTLP + CloudWatch metrics (`references/monitoring-and-iam.md`) |
| To restrict which tools/APIs an AGENT can call | **Not this skill** — AgentCore Gateway/Policy instead |
| Simple single-app Bedrock calls, no cross-team governance | Plain Converse API — `skills/amazon-bedrock/references/model-invocation.md`, not this skill |
| Centralized Bedrock cost governance *without* wanting to stand up a gateway resource at all | Also check the account-level **AI cost governance dashboard** (GA, AWS Billing and Cost Management) and **AgentCore cost visibility** — see the `devops`/`architect` agents' 2026 additions. Bedrock Gateway is the enforcement layer; those are the dashboards. |

## Common Workflows (references index)

| Reference file | Covers |
| --- | --- |
| `references/policy-authoring.md` | Getting-started tutorial, policy document structure, versions/validation/activation/simulation, defining aliases, target filtering |
| `references/authentication.md` | `AWS_IAM` (SigV4/API key) and `CUSTOM_JWT` authorizers, identity labels, claim rules, admitting callers by group |
| `references/routing-and-providers.md` | Declaring Bedrock (`geo`) and third-party providers, weighted traffic splitting, rate cards for third-party pricing |
| `references/spend-and-rate-limits.md` | Limits, entries/`match`, caps, periods/refill, how cost is calculated and charged, crediting a user's balance, limit headers |
| `references/reliability.md` | Same-provider retries, failover, circuit breakers, encrypted-reasoning handling across providers |
| `references/monitoring-and-iam.md` | Gateway logs (S3/OTLP), CloudWatch metrics, CloudTrail, full IAM action/condition-key reference, resource-based policy, cross-account sharing |
| `references/troubleshooting-and-quotas.md` | Every refusal code with cause and fix, common control-plane problems, all documented quotas |
| `references/client-integration.md` | curl/Python/boto3 SigV4, OpenAI SDK, Anthropic SDK, Claude Code, and Codex configuration against a gateway |

## Critical Warnings

- **A bare Bedrock model ID is always refused** (`400 gateway_model_not_served`). Callers must name an alias the policy defines or a system (cross-Region) inference profile ID like `us.anthropic.claude-haiku-4-5` — never `anthropic.claude-haiku-4-5`. If a caller needs to keep sending an unchanged model ID, define an alias whose `name` and `model` are both that ID.
- **Limits fail closed, not open.** If the gateway can't check a limit, it refuses with `503 admission_unavailable` rather than serving the request unmetered. This is a deliberate, safe-to-retry design choice — don't "fix" a transient 503 here by loosening a limit.
- **A dollar limit can go negative.** Spend is charged after the response completes, so a single expensive request can overdraw a balance; the *next* request is refused until it refills. Size dollar caps with this overrun margin in mind, especially for long-output or long-running requests.
- **Activation takes up to ~60 seconds to reach every host.** Don't test immediately after activating; some requests can still run under the previous version briefly.
- **The gateway path is public-endpoint only.** Not reachable via PrivateLink/VPC endpoints or FIPS endpoints. If a user's architecture requires private connectivity to Bedrock, Bedrock Gateway doesn't fit that requirement as-is.
- **Target filtering is not an IAM substitute.** Filtering narrows candidate models for convenience/UX; IAM is still the hard security boundary and is evaluated on every remaining candidate. Never tell a user that target filtering alone is sufficient to keep a caller off a model they shouldn't reach — grant/deny that in IAM too.
- **This is preview.** No published pricing beyond "you pay for the underlying Bedrock/third-party usage", no SLA, and the policy language itself has fields that can be *stored* but not yet *activated* (several `Not available` markers exist — see `references/policy-authoring.md`). Say so when a user is deciding whether to build on it today.

## Troubleshooting Quick Reference

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Every control-plane call returns `ValidationException`: "operation not recognized" | Account not yet admitted to the preview in this Region | Complete AWS's preview access form; this isn't a config bug |
| `401`, no code, "This gateway does not take this credential" | Wrong credential type for the authorizer | Match `credential_types`/authorizer type to what the client actually sends |
| `400 gateway_model_not_served` for a model that works directly on Bedrock | Caller sent a bare model ID | Use the inference profile ID or an alias |
| `429 gateway_spending_limit_exceeded`, long `retry-after` | A windowed daily/weekly/monthly cap is used up | Wait, or `UpdateGatewayLimitBalance` to credit the exact bucket (verify the dimension value via `SimulateGatewayPolicy` first) |
| Policy change doesn't seem to apply | Didn't wait ~60s after activation, or checked the wrong version | `GetGateway.activePolicyVersion` is the only authoritative answer |

Full reference: `references/troubleshooting-and-quotas.md`.

## Related Skills

- `skills/amazon-bedrock/SKILL.md` — plain Bedrock model invocation, Guardrails, Knowledge Bases, AgentCore (including `references/agentcore-gateway.md` for the *other* Gateway)
- `steering/security-policies.md` — IAM/KMS defaults this skill's examples should still follow (least privilege, AWS-managed-key-first, etc.)
