# AWS Agent Toolkit Skills Audit

Date: 2026-06-23 (re-verified 2026-12-16, see "Re-verification" below)

## Re-verification (2026-12-16)

Prompted by a review of the "Stop Rebuilding Agents: Package Domain Expertise as Skills" talk
(ai.engineer, Barry Zhang & Mahesh Murag) — its core principles (progressive disclosure, skills
complement MCP rather than duplicate it, treat mature skills like software with versioning) match
this audit's own original reasoning closely, so this was a good prompt to re-check it rather than
assume it's still accurate.

- **Confirmed still valid**: live-checked `aws-serverless` and `aws-iam` via `search_documentation`
  (topic `agent_skills`) — both still exist and are retrievable on demand. The 2026-07-21 trim
  decision below holds; nothing regressed.
- **New finding — `aws-serverless` has grown.** It now explicitly "routes serverless requests to a
  compute form factor" and "decides Event Functions on-demand vs Managed Instances, Web Functions,
  MicroVMs" — i.e., the Lambda execution-model selection framework this repo's own
  `aws-serverless-patterns` skill had manually written in from re:Invent 2026 research. **Action
  taken**: trimmed that section in `aws-serverless-patterns/SKILL.md` to a short pointer at
  `aws___retrieve_skill` instead of a static (and inevitably staling) write-up, keeping only the
  two repo-specific opinions a generic skill wouldn't know (no provisioned concurrency, ever;
  SnapStart covers both packaging types).
- **New finding — a general `aws-cdk` managed skill now exists** ("best practices, stack
  architecture, and construct patterns," TypeScript or Python). This does **not** make
  `cdk-infrastructure-patterns` a new trim candidate — the custom skill's actual content
  (CDK-Python-ONLY stance, the `deploy.sh`-is-the-only-deployment-method rule, this repo's exact
  Cognito MFA-off default, the specific Resource Group migration procedure) are this repo's own
  opinions that a generic managed skill has no way to know or enforce. The original audit's "keep"
  criterion was never "no managed skill exists on the same general topic" — it was "no managed
  skill encodes this repo's specific opinions," which still holds.
- **Added a missing cross-reference**: `amazon-bedrock/SKILL.md`'s capability-routing table didn't
  mention the newer `amazon-bedrock-gateway` skill at all — a one-way gap (the gateway skill already
  pointed back). Fixed.
- **Frontmatter consistency**: standardized a `version: 1` field across the 16 skills that didn't
  have one (only `amazon-bedrock` and `amazon-bedrock-gateway` had it before). `godaddy-cli` keeps
  its vendored `version: 0.2.0` unchanged (tracks the upstream GoDaddy skill's own version, not
  this repo's). `workshop-studio-workshop` already carries its own `metadata.version` (externally
  managed via Brazil/AIM — not edited here, consistent with it being gitignored and out of this
  repo's authorship).
- **No new content found that should be deleted.** Every finding this pass was additive/corrective
  (a trim of duplicated content, a missing cross-reference, consistency fields) — nothing met the
  bar for the destructive "requires explicit owner sign-off" path below.

## Why this audit exists

The **AWS MCP Server (Agent Toolkit for AWS)** went GA in May 2026. Our `aws-mcp-server`
already points at the managed endpoint (`mcp-proxy-for-aws@latest →
https://aws-mcp.us-east-1.api.aws/mcp`). That managed server now exposes:

- `aws___retrieve_skill` — pulls curated AWS skills **on demand**
- **Agent SOPs** — pre-built best-practice workflows
- `aws___search_documentation` — authoritative docs (consolidates AWS Knowledge MCP + AWS API MCP)

Several skills bundled in this repo are **local copies of the same awslabs skills** the managed
server can now retrieve on demand. This audit MARKS the overlap. **It does not delete anything** —
trimming is destructive and requires explicit owner sign-off (see "Decision" below).

## New Agent Toolkit core skills (retrieve on demand — do not vendor)

- **`aws-auth`** (added Aug 2026) — Amazon Cognito user pool/identity pool setup, managed login/OAuth flows, tokens, JWT authorizers, passkey/WebAuthn, threat protection, Lambda triggers. Retrieve via `aws___retrieve_skill` when doing Cognito work — do NOT vendor a local copy (same on-demand pattern as the retired skills below). **Its default guidance recommends the Cognito hosted UI — this repo's `aws-auth-cognito.md` "Custom Login UI (MANDATORY)" rule overrides that; never follow the skill's hosted-UI steer.** See the cross-reference in `steering/aws-auth-cognito.md`.
- **Amazon Redshift skills** (added under the `aws-data-analytics` plugin, Aug 2026) — SQL syntax reference, metadata discovery, data loading patterns, materialized views, and migration workflows (discovery → schema/SQL conversion → data movement → validation → performance comparison) for both provisioned clusters and Serverless workgroups. Retrieve via `aws___retrieve_skill` when doing Redshift work — no local vendoring needed, same on-demand pattern. Not yet used in any project this repo has built.

## AgentCore Gateway Connectors — checked, no Agent Toolkit overlap (Aug 2026)

`aws___search_documentation` (topic `agent_skills`) was queried for AgentCore/Gateway/Bedrock coverage while writing `skills/amazon-bedrock/references/agentcore-gateway.md`'s Connectors guidance (Web Search Tool, Managed Knowledge Bases). No matching skill exists in the managed registry — this is Bedrock/AgentCore **product** documentation, not an Agent Toolkit **skill**, so there's nothing to retrieve on demand here and no vendoring decision to make. Keep maintaining this guidance directly in the `amazon-bedrock` skill (already the "keep" exception above) rather than expecting the managed server to serve it.

## Bundled awslabs skills (trim candidates)

These 15 directories were vendored from `awslabs/mcp` (each has a `SKILL.md`, dated 2026-05-06).
The managed server can serve equivalents via `aws___retrieve_skill` / Agent SOPs:

| Skill dir                                     | Trim candidate?    | Note                                                                                                                                                                    |
| --------------------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `amazon-bedrock`                              | **Keep (for now)** | We extended it (AgentCore harness GA note); also referenced directly by `ai-builder` as a `skill://` resource. Re-vendor from upstream only if we drop the local edits. |
| `aws-serverless`                              | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `aws-observability`                           | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `aws-iam`                                     | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `aws-cloudformation`                          | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `aws-billing-and-cost-management`             | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `aws-messaging-and-streaming`                 | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `securing-s3-buckets`                         | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `creating-secrets-using-best-practices`       | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `setting-up-cloudwatch-alarm-notifications`   | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `troubleshooting-application-failures`        | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `debugging-lambda-timeouts`                   | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `connecting-lambda-to-api-gateway`            | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `connecting-lambda-to-dynamodb`               | Trim candidate     | Retrievable on demand                                                                                                                                                   |
| `routing-traffic-with-route53-and-cloudfront` | Trim candidate     | Retrievable on demand                                                                                                                                                   |

## Custom skills (KEEP — unique to this repo, not in the managed server)

`cdk-infrastructure-patterns`, `react-frontend-patterns`, `aws-serverless-patterns`,
`testing-patterns`, `deploy-on-aws`, `deploy.sh.template`, `gitignore.template`,
`package.json.template`, `aws-architecture-diagram`, `aws-diagram-png`, `aws-diagram-html`,
`mcp-tool-discovery`, `email-template-rendering` + `email-templates/`, `cognito-email-migration`,
`cognito-passkey-auth`, `personal-rules-management`, `reinvent-stack-toolkit`,
`amazon-bedrock-gateway` (added Dec 2026, preview-only Bedrock Gateway service, not yet in the
managed server's registry at all since it isn't publicly documented yet).

These encode this repo's opinions (CDK-Python-only, deploy.sh contract, custom email
standards, personal-rules protocol) and have **no managed-server equivalent**. Keep all.

Not in this list: `godaddy-cli` (vendored from GoDaddy's own official agent skill, a different
vendor entirely, not an AWS Agent Toolkit skill or audit candidate) and `workshop-studio-workshop`
(externally managed via Brazil/AIM, gitignored, not authored in this repo).

`cypress-to-playwright-migration.md` and its companion Playwright/Cypress migration templates
(`playwright-fixtures.template.ts`, etc.) were removed — the Cypress→Playwright migration is
complete across every project in this config, so the migration runbook and its examples no
longer serve a purpose. `openobserve-telemetry` was retired on 2026-09-28. The `reinvent`
agent no longer uses OpenObserve or any baked-in OTel baseline; observability is now
specified per-project in the build prompt using native AWS services (OpenTelemetry into
CloudWatch). The skill and all OTel/OpenObserve wiring were removed from the `reinvent`
agent, its prompt, and the `reinvent-stack-toolkit` skill.

Note: `deploy.sh.template`/`gitignore.template`/`package.json.template` were briefly deleted
alongside the `reinvent`-specific template cleanup, then restored (2026-10-02) — `reinvent`
never used these three (it has no `deploy.sh` contract and no file-based skeleton), but
`serverless`/`web-builder`/`master`/`architect` and the repo-wide `deploy.sh` MANDATORY
contract (`steering/aws-deploy-contract.md`, `skills/deploy-on-aws/SKILL.md`) still depend on them.

## Trade-off (why this is "mark," not auto-"trim")

Retiring the 15 vendored awslabs skills would:

- **Pro:** less to maintain/re-vendor; the managed server stays current automatically.
- **Con:** loses offline/`/skill-name` slash-command access and progressive frontmatter loading;
  each use becomes an on-demand `aws___retrieve_skill` round-trip; exact skill names/coverage on
  the managed server should be confirmed before deleting local copies.

## Decision

> **EXECUTED 2026-07-21** — owner approved; the 14 trim-candidate directories were deleted.
> `amazon-bedrock` retained (locally extended). Retrieve equivalents on demand via
> `aws___retrieve_skill` / `aws___search_documentation` (topic filter `agent_skills`).

- **Now:** MARK only (this document). Keep `amazon-bedrock` regardless (locally extended + referenced by `ai-builder`).
- **Before trimming:** confirm each trim-candidate has a managed-server equivalent via
  `aws___search_documentation` (topic filter `agent_skills`) / `aws___retrieve_skill`, then remove the
  vendored copies in a single reviewed change. Deletion is destructive — owner sign-off required.
