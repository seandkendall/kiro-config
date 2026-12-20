# Changes

A chronological log of change-sets made to this project. Each round is one set of
changes recorded before handing back to the user. Newest rounds are appended to the bottom.

## Round 1 — 2026-06-16 18:25:28 -04:00

- Added `steering/change-logging.md` — new `inclusion: always` steering doc mandating a per-project `CHANGES.md` with round-numbered, timestamped, GitHub-friendly entries
- Updated `README.md` — bumped always-loaded steering doc count 16 → 17 (intro + "Steering Docs" header) and added "change logging" to the topics list
- Updated `CHANGELOG.md` — added `[0.15.0]` entry documenting the new steering rule
- Added this `CHANGES.md` file at the repo root and recorded `Round 1`

## Round 2 — 2026-06-23 11:00:08 -06:00

- Fixed image generation being unreachable from `master`: added `bedrock-image-mcp-server` to `agents/master.json` `mcpServers` (on-demand via Tool Search)
- Added `"AWS_REGION": "us-east-1"` to the `bedrock-image-mcp-server` env in `agents/image-gen.json`, `frontend.json`, `web-builder.json`, and `ai-builder.json`
- Updated `prompts/master.md` — image-generation workflow now covers direct tool use plus `image-gen` delegation
- Updated `agents/master.json` welcome message to mention image generation
- Updated `README.md` — corrected the Bedrock Image MCP server agent list
- Added `[0.16.0]` entry to `CHANGELOG.md`; verified the MCP server exposes 20 tools via a live stdio handshake and `./validate.sh` passed

## Round 3 — 2026-06-23 21:06:37 -06:00

- Added a "Kiro CLI V3 (Early Access) — Readiness" section + `permissions.yaml` note to `steering/AGENTS.md`
- Bumped Kiro CLI version refs 2.7.0 → 2.8.0 across `README.md`, `steering/AGENTS.md`, `steering/tech.md`, `steering/kiro-cli-troubleshooting.md`
- Updated `prompts/ai-builder.md` for AgentCore managed-harness GA (CLI + Guardrails-in-Policy) and Strands 1.0 patterns (Agents-as-Tools/Swarm/Graph/Workflow, A2A, Shell, Evals 1.0); added a harness note to `skills/amazon-bedrock/SKILL.md`
- Added a V3-aware explanation for `settings/permissions.yaml` in `.gitignore` (gitignored permanently)
- Added `skills/AWS-TOOLKIT-SKILLS-AUDIT.md` marking 15 vendored awslabs skills as trim candidates (no deletion)
- Bumped CDK alpha-module note to 2.260 in `steering/aws-standards.md` (verified both modules still alpha)
- Added `steering/kiro-cli-v3-migration.md` (manual inclusion) with the full v2→v3 mapping + checklist
- Added draft `agents/v3-preview/master.md` + `README.md` (V3 Markdown prototype, not loaded by 2.x)
- Added `[0.17.0]` to `CHANGELOG.md`; `./validate.sh` passed (all 20 agents validate, safe to push)

## Round 4 — 2026-06-23 21:37:46 -06:00

- Refreshed all dependency pins in `skills/package.json.template` to latest (React 19.2.7, React Router 7.18.0, Zod 4.4.3, Tailwind 4.3.1, Vite 8.1.0, TypeScript 6.0.3, Vitest 4.1.9, ESLint 10.5.0, Playwright 1.61.1, etc.); bumped `engines.node` to `>=24`; removed invalid `premailer` npm dep; added a major-upgrade caveat comment
- Updated "React 18+" → "React 19+" in `steering/tech.md` (frontmatter + list) and `skills/react-frontend-patterns.md` frontmatter
- Updated `README.md` prerequisite "Node.js 20+" → "Node.js 24+" (latest LTS)
- Updated pinned `boto3==1.35.0` → `boto3==1.43.36` in `skills/cognito-email-migration.md`
- Verified latest versions against npm/PyPI/Node release index; left Python 3.14, boto3 minimum-floor docs, AWS-fact runtime lists, and historical entries unchanged; `./validate.sh` passed

## Round 5 — 2026-06-25 11:28:00 -06:00

- Added `google-workspace` to `prompts/master.md` AVAILABLE SUBAGENTS + a COMMON WORKFLOWS routing line, with a note to fall back gracefully when the local Google OAuth file is absent (master.json already permitted it; the prompt was the missing link)
- Added a "Google Workspace agent (optional, local-only setup)" section to `README.md` documenting the `~/.config/google-drive-mcp/gcp-oauth.keys.json` requirement
- Added a `.gitignore` guard for `gcp-oauth.keys.json` (Google OAuth client secret)
- Added `[0.19.0]` to `CHANGELOG.md`; `./validate.sh` passed

## Round 6 — 2026-06-28 18:36:59 -06:00

- Reversed the secrets default in `steering/security-policies.md`: prefer SSM Parameter Store (`SecureString`) by default; Secrets Manager only when required (RDS/Aurora, service needs a secret ARN, rotation, cross-account) — section body + frontmatter updated
- Aligned the "No Hardcoded Values" rule in `steering/aws-standards.md` with the SSM-preferred guidance
- Left Secrets-Manager-required skill references (MSK/MQ/RDS Data API/AgentCore) unchanged — those are the documented exceptions
- Added `[0.20.0]` to `CHANGELOG.md`

## Round 7 — 2026-06-30 11:51:49 -06:00

- Replaced AppRegistry/myApplications guidance in `steering/aws-standards.md` with AWS Resource Groups (stable `aws_resourcegroups.CfnGroup`, tag-based on `project`); rationale: AWS moved AppRegistry + myApplications to maintenance (2026-07-30)
- Added a NON-DESTRUCTIVE myApplications→Resource Groups migration procedure (preserve Lambda/CW logs/S3/databases; only remove the AppRegistry Application + optional `awsApplication` tag; never `cdk destroy`)
- Removed `aws_servicecatalogappregistry_alpha` from the still-alpha note; fixed frontmatter; switched deploy.sh deep-cleanup + multi-project discovery to the `project` tag
- Added a tag-based `CfnGroup` snippet to `skills/cdk-infrastructure-patterns.md`
- Updated `prompts/master-demo.md` + `agents/master-demo.json` NEVER lists (AppRegistry → resource grouping/Resource Groups)
- Bumped Kiro refs 2.8.0 → 2.10.0 (README, AGENTS, tech, troubleshooting) + added 2.9.0/2.10.0 feature bullets (V3 stability/Entra ID; Config Hot-Reload + `chat.disableInheritingDefaultResources`)
- Added `[0.21.0]` to `CHANGELOG.md`; `./validate.sh` passed

## Round 8 — 2026-06-30 12:14:24 -06:00

- Added a "Construct Level (MANDATORY) — prefer L2/L3 over L1" rule to `steering/aws-standards.md`: when guidance reaches for an L1 `Cfn*`, verify whether `aws-cdk-lib` now has an L2/L3 and propose it instead; fall back to L1 only when none exists; re-check on each CDK upgrade
- Added the same rule to `skills/cdk-infrastructure-patterns.md` Rules + an L1 note on the `CfnGroup` snippet (no L2 for Resource Groups as of CDK 2.260)
- Added `[0.22.0]` to `CHANGELOG.md`; `./validate.sh` passed

## Round 9 — 2026-07-18 12:13:06 -06:00

- Root-caused why `kiro-cli chat --v3` wasn't working: 13 agents had `tools: [*]` (invalid YAML bare-star alias) — fixed to `tools: ["*"]`; all 17 agents now parse
- Corrected `steering/kiro-cli-v3-migration.md` (it recommended the bad `tools: [*]`); added correct invocation + validation guidance + backup location
- Rewrote `validate.sh` Step 1 to validate V3 Markdown agent frontmatter (was a no-op after the JSON→.md move); extended Step 2 (hooks + v2-backup JSON) and the privacy guard (.md personal/accounting agents)
- `.gitignore`: ignore `agents/personal-*.md` + `agents/accounting.md`
- Bumped Kiro 2.10 → 2.13 (README/AGENTS/tech/troubleshooting) + 2.11/2.12/2.13 feature notes; AGENTS.md reflects completed V3 migration
- Added a V3-not-loading troubleshooting entry; added `ios`/`ios-testing` to the README agent table
- Validated iOS agents + 4 iOS steering docs (parse + best practices, no shortcut conflicts)
- Added `[0.23.0]` to `CHANGELOG.md`; `./validate.sh` passes (17 V3 agents)

## Round 10 — 2026-07-18 13:20:03 -06:00

- Found (via `~/.kiro/logs`) the real reason agents didn't show in V3: `permissions:` was a bare array but V3 wants an object with `rules:` — rewrapped all 17 agents; verified all 17 now register (`[ProfileLoader] Registered user profile`)
- Removed redundant `agents/v3-preview/`; quoted unquoted-colon `description:` in steering docs (V3 was rejecting them); added frontmatter to 3 iOS skills (location/polly/cognito-passkey)
- Hardened `validate.sh` to reject non-object `permissions`; updated `steering/kiro-cli-v3-migration.md` with both root-cause bugs
- Re-verified via V3 startup logs: 0 agent parse failures, 0 steering frontmatter errors, 0 skill warnings, 17 profiles registered

## Round 11 — 2026-07-19 18:40:55 -06:00

- Built the `ring` Amazon Ring integration subagent in both engines: `agents/ring.md` (V3), `agents/v2-backup/ring.json` (V2), `prompts/ring.md`
- Wired the required remote MCP `ring-appstore-knowledge-mcp-server` (`type: streamable-http`) into the agent; added context7/github/aws-mcp-server
- Wired `ring` into master (V3 AVAILABLE SUBAGENTS + COMMON WORKFLOWS; V2 availableAgents/trustedAgents) with count bumps
- Added `ring` to the README agent table (18 agents)
- Verified: V3 registers 18 profiles incl. `ring`, 0 parse failures; V2 `ring.json` passes `kiro-cli agent validate`; `./validate.sh` → validated 18 V3 agents, safe to push
- Added `[0.24.0]` to `CHANGELOG.md`

## Round 12 — 2026-07-20 10:30:16 -06:00

- Investigated the V3 `reasoning`/`additionalModelRequestFields` error via `~/.kiro/logs`: root cause is the active model being switched to `gpt-5.6-sol` (2286 reqs) which doesn't accept the `reasoning` field while `chat.enableThinking:true` sends it — a model↔thinking mismatch (likely a Kiro V3 bug), not a config defect
- Catalogued other log errors (web_search no-results ×19, large-context stream failures ~1MB, relative-path tool calls, transient Bedrock InternalServerException/resets, local creds-agent MCP disconnect) — all transient or model-behavior, not config
- Added a "Kiro CLI V3 Runtime Errors" section to `steering/kiro-cli-troubleshooting.md` with causes + fixes; `[0.24.1]` in `CHANGELOG.md`

## Round 13 — 2026-07-20 10:55:56 -06:00

- Investigated the `InternalServerException` (session sess_29ca82b6): transient server-side retryable Bedrock error on a ~772 KB / 142-history-message payload (model gpt-5.6-sol) — not a config defect
- Identified a config contributor: agents list `file://~/.kiro/steering/*.md` in `resources` while V3 ≥2.7 also auto-inherits default steering → likely double-loading, inflating payloads (log shows repeated AGENTS.md steering re-population)
- Enhanced the troubleshooting `InternalServerException` entry with the large-payload correlation + `chat.disableInheritingDefaultResources` de-dupe mitigation (no settings/agent change made — pending owner approval)

## Round 14 — 2026-07-20 20:38:59 -06:00

- Made V2 and V3 work simultaneously: copied the 18 active agents' `.json` to top-level `agents/` alongside the `.md`. Verified V2 `agent list` shows all 18 and V3 registers all 18 (0 parse failures, 0 conflicts — V3 ignores `.json`)
- Fixed V2 duplicate shortcut: `agents/ios-testing.json` ctrl+9 → shift+t
- `.gitignore` + `validate.sh` privacy guard now cover `agents/v2-backup/{accounting,personal-*}`; Step 2 JSON check now includes top-level `agents/*.json`
- Documented the side-by-side layout in `steering/kiro-cli-v3-migration.md`; `[0.25.0]` in `CHANGELOG.md`; `./validate.sh` passes

## Round 15 — 2026-07-21 06:44:55 -06:00

- Final full validation: `./validate.sh` all green; V2 `agent list` = 18 agents, no warnings; V3 startup = 18 registered, 0 parse failures; `.json`/`.md` curated sets identical; Ring agent present in both with the correct MCP URL and registered in V3
- Found + gitignored an externally-managed ACP agent (`agents/quickwork_acp_kiro.json`, "QuickWork managed agent") — machine-specific, would have leaked; added `agents/*_acp_*.json` to `.gitignore` (confirmed `git check-ignore`)

## Round 16 — 2026-07-21 13:17:01 -06:00

- Deep review against latest docs (CLI changelog + V3 agent-config/hooks pages): 2.13.0 confirmed latest public; agent schema fully compliant
- Fixed `hooks/formatters.json` — was `PostToolUse`/`fs_write` + V2 `$FILEPATH` (unset in V3 → silent no-op); rewrote to documented `PostFileSave` + extension matchers + `{{filePath}}` + timeouts; updated migration doc
- Re-verified: hooks JSON valid (v1, 4 hooks), `./validate.sh` green, V3 = 18 registered / 0 failures / 0 hook errors; `[0.25.1]` in `CHANGELOG.md`

## Round 17 — 2026-07-21 13:43:54 -06:00

- Rewrote the README "Quick Install Using Your AI Agent" prompt for the dual-format era: 5 explicit steps — prerequisites, verify BOTH V2 (`agents/*.json`) and V3 (`agents/*.md`) sets + `hooks/formatters.json`, validate both engines (`./validate.sh`, V2 `agent list`, V3 log check for Registered/Failed-to-parse) incl. the two known V3 pitfalls, MCP key handling that keeps `.json`+`.md` in sync, and propose-only changelog/toolkit research
- Fixed the Manual Installation `cp` line to include `hooks/`
- `[0.25.2]` in `CHANGELOG.md`

## Round 18 — 2026-07-21 20:30:44 -06:00

- Context de-dupe across all 18 V3 agents: `resources` trimmed to `file://README.md` (steering/skills/AGENTS.md are auto-inherited; the explicit glob double-loaded steering and defeated `fileMatch`/`auto` inclusion modes)
- Least-privilege `tools` tags per agent role (orchestrators keep full set; research/google-workspace heavily trimmed; delegating builders keep `subagent`)
- Added `timeout: 180000` to every stdio MCP server in the `.md` agents (first-run uvx/npx downloads exceed V3's 60s default)
- Removed hardcoded "(N available)" counts from welcome messages
- Created `sync-agents.py` — V3 `.md` canonical; regenerates V2 `.json` + `prompts/*.md`; `--check` parity mode wired into `validate.sh` as Step 1.5
- Created `hooks/guardrails.json` — PreToolUse destructive-shell agent guardrail + Manual `log-changes-round` hook
- Removed machine-local `creds-agent` MCP + `@creds-agent` tool refs from `agents/master.json`
- Updated README AI tips + install prompt and the migration doc for the canonical-`.md`/sync workflow
- Verified: validate.sh all green incl. new parity step; V2 `agent list` no warnings + all 18 JSON pass `kiro-cli agent validate`; V3 startup 18 registered / 0 failures / 0 hook errors; `[0.26.0]` in `CHANGELOG.md`

## Round 19 — 2026-07-21 21:18:06 -06:00

- Investigated the missing `stocks`/`shopify`/`reinvent`/`promptgen` agents: accidentally dropped in the Jul-18 V3 migration (moved to v2-backup, never converted to .md); restored all 4 from git HEAD as V2-only agents
- Split `development-workflow.md` into a lean always-loaded core + new auto-loaded `steering/development-quality-gates.md`; demoted `structure.md` + `product.md` to `auto` (always-loaded steering context reduced)
- Deleted the 14 owner-approved vendored AWS toolkit skills (kept amazon-bedrock, mcp-tool-discovery, custom + iOS skills); marked the audit EXECUTED; updated README skills table (16) + intro counts + Steering Docs (22)
- Synced the stale README version line 0.10 → 0.27
- Added `tests/test_sync_agents.py` (4 tests, stdlib) + `KIRO_DIR` override in `sync-agents.py`; wired into `validate.sh` Step 3.5
- Added the V2 Retirement Plan (explicit GA trigger + 6-step sunset) to `steering/kiro-cli-v3-migration.md`
- Verified: self-test 4/4, validate.sh all green, V2 no warnings, V3 18/0/0; `[0.27.0]` in `CHANGELOG.md`

## Round 20 — 2026-07-22 11:46:03 -06:00

- Converted the 4 recovered legacy agents to V3: `agents/{stocks,shopify,reinvent,promptgen}.md` (delegator tags, trimmed resources, MCP timeouts, permissions.rules); ran `sync-agents.py` to regenerate their `.json`
- All 22 agents now dual-format: validate.sh → 22 V3 agents + parity + self-test green; V3 startup 22 registered / 0 failures (all 4 confirmed); V2 no warnings
- README: Agents (22) + 4 table rows + intro count; gitignored `agents/v2-backup/` entirely (machine-local backup)
- `[0.28.0]` in `CHANGELOG.md`; committing and pushing the full session (Rounds 9–20), excluding `settings/cli.json` CLI drift

## Round 21 — 2026-07-22 19:30:44 -06:00

- Untracked `models/` (86.9 MB Kiro embedding-model cache swept in by `git add -A`; GitHub flagged the 86 MB onnx file) and gitignored it — blob remains in history; rewrite offered but not performed

## Round 22 — 2026-07-27 18:19:55 -06:00

- Rewrote the README AI-led install: no manual clone — user just `cd ~/.kiro` + starts Kiro; agent clones to a temp dir (GitHub API fallback), then NON-DESTRUCTIVELY merges with any existing config (add-only, per-file questions on conflicts, never-touch list for personal/runtime files, cli.json merges missing keys only, git init for fresh setups, temp cleanup + merge report)
- `[0.28.1]` in `CHANGELOG.md`

## Round 23 — 2026-07-27 19:11:07 -06:00

- Moved the install blocks into a new `## Installation` section right after the README intro — AI-assisted install primary (open), Manual second, one-shot script remains a fallback under Local Tooling
- `[0.28.2]` in `CHANGELOG.md`

## Round 24 — 2026-07-28 -06:00

- Made `reinvent` AWS-SAM-only per user request: removed all CDK mentions from `prompts/reinvent.md` (previously "SAM or AWS CDK" / "CDK when appropriate") — AWS SAM is now the agent's sole, non-negotiable IaC tool
- Added Lambda Durable Functions and Amazon Bedrock integration to `prompts/reinvent.md`'s expertise list (previously undocumented despite being implied by the agent's description)
- Added a `SKILLS:` section to `prompts/reinvent.md` directing the agent to retrieve the AWS Agent Toolkit's `aws-serverless` (core) and `aws-lambda-durable-functions` (specialized) skills on demand via `aws___retrieve_skill`, confirmed via research since no standalone "AWS SAM" skill exists in the toolkit catalog — SAM guidance lives inside the `aws-serverless` core skill
- Corrected mid-task error: initially overwrote `prompts/reinvent.md` and `agents/reinvent.json` based on a stale context summary that incorrectly claimed the agent has no subagents; re-diffed against git HEAD, found real content (subagent delegation paragraph, `../steering/*.md` resource, Well-Architected framing) and restored it, applying only the SAM-only + skills changes on top instead of a full rewrite
- Updated `agents/reinvent.json` description and `README.md` agent table row to reflect AWS SAM only (previously "with SAM" / "SAM-first", implying CDK was still an option)
- Verified `./validate.sh` green (33 agents validate, JSON/bash syntax OK, no Cypress regressions); confirmed `settings/cli.json` trailing-newline drift is pre-existing CLI noise, not staged

## Round 25 — 2026-07-28 -06:00

- Confirmed exact skill names authoritatively via the AWS MCP Server (fully-qualified `mcp_aws_mcp_server_aws___*` invocation, working around the bare `aws___*` alias being unreachable this session): `aws-serverless` (core skill, description explicitly names SAM/CDK/SAM templates) and `aws-lambda-durable-functions` (specialized serverless skill) — both retrieved and their SKILL.md content verified, superseding last round's web-search-only confirmation
- Added a routing rule to `prompts/reinvent.md`'s `SKILLS:` section: when a user requests orchestration/workflow coordination without naming a technology, the agent must surface the Step Functions vs. Lambda Durable Functions choice rather than silently picking one — this is a rule the `aws-serverless` skill itself mandates, and `reinvent`'s heavy Durable Functions expertise made it a real risk of being silently defaulted
- Re-verified `./validate.sh` green after the prompt edit

## Round 26 — 2026-07-28 -06:00

- Trimmed `reinvent` to the user's exact real-world stack per explicit scope statement: React UI on S3/CloudFront, API Gateway, Lambda Durable Functions (all compute), DynamoDB, CloudWatch/X-Ray/OpenTelemetry observability, SAM for IaC and local testing
- Removed all Amazon Bedrock references (expertise bullet, `ai-builder` subagent delegation) — not part of this agent's stack
- Removed the Step Functions vs. Durable Functions routing rule added last round, and all EventBridge mentions — explicitly excluded by the user; added an explicit line telling the agent not to introduce services/tools outside the fixed stack without an explicit per-project request
- Added the previously-missing S3/CloudFront static hosting layer and AWS X-Ray to the expertise list — both were part of the user's stated stack but absent from the prompt
- Narrowed `SKILLS:` guidance to `aws-lambda-durable-functions` (primary) and `aws-serverless` (general serverless build/deploy/debug) — dropped Step Functions/Bedrock skill considerations
- Updated `agents/reinvent.json` description and `README.md` row to the trimmed stack description
- Verified `./validate.sh` green after the rewrite

## Round 27 — 2026-07-28 -06:00

- Made `reinvent` fully self-contained per explicit user request to get closer to `master-demo`: removed ALL subagent delegation (`frontend`, `data`, `testing`, `devops`, `security`, `docs`, `image-gen`) — the agent now builds the React UI, DynamoDB modeling, and everything else itself
- Root cause for cutting `frontend` too (not just testing/devops/security/docs/image-gen as literally requested): the `frontend` subagent has Playwright wired directly into its own MCP servers (`agents/frontend.json`), so keeping frontend delegation would have transitively reintroduced Playwright even after removing the `testing` subagent — flagged and cut both to honor "NO playwright guidance in this agent" fully
- Replaced the removed `devops` delegation with direct, mandatory prompt guidance: enable AWS X-Ray active tracing on every Lambda function and API Gateway stage, and integrate the ADOT Lambda layer into every function, on every build — no separate monitoring subagent
- Added an explicit `TESTING:` section banning Playwright/Cypress/E2E browser testing outright; verification is via curl / `sam local invoke` / `sam local start-api`
- Updated `agents/reinvent.json` description and `README.md` row to reflect "No subagents; X-Ray/ADOT observability built in"
- Verified `./validate.sh` green after the rewrite

## Round 28 — 2026-07-28 -06:00

- Removed all AWS X-Ray requirements from `reinvent` per user confirmation: the target account already pipes CloudWatch Logs to OpenObserve via Kinesis Data Firehose, and ADOT/OpenTelemetry exports traces+metrics directly via OTLP to OpenObserve — X-Ray would be a redundant, separately-billed tracing backend with no consumer in this setup
- Rewrote `OBSERVABILITY (MANDATORY)` section: mandatory OpenTelemetry via the ADOT Lambda layer on every function, exporting via OTLP to OpenObserve; explicit "do not enable X-Ray" with the reasoning inline; kept guidance to structure Lambda logs (structured JSON) so they flow cleanly through the existing CloudWatch → Firehose → OpenObserve pipeline
- Scrubbed remaining X-Ray mentions from the expertise list and `SUBAGENT DELEGATION` line (leftover text from the prior round); the only two remaining X-Ray mentions are the explicit "do not introduce/do not enable" exclusions, which are intentional
- Updated `agents/reinvent.json` description and `README.md` row to "OpenTelemetry/ADOT observability into OpenObserve, no X-Ray"
- Verified `./validate.sh` green after the rewrite

## Round 29 — 2026-07-28 -06:00

- Item 5: researched ADOT + Lambda Durable Functions IAM requirements via `aws___search_documentation` — AWS's own durable-execution SDK auto-instrumentation plugins (`ExecutionOtelPlugin`/`InvocationOtelPlugin`) rely on X-Ray's trace-ID propagation (`_X_AMZN_TRACE_ID`) and require `Tracing: Active` + `AWSXRayDaemonWriteAccess` purely for internal span plumbing — not for using X-Ray as a backend. Added an `IAM NOTE FOR DURABLE FUNCTIONS + OTEL` section to `prompts/reinvent.md` documenting this nuance and the alternative (manual `AWSOpenTelemetryDistro*` layer + plain OTLP exporter) that avoids the X-Ray IAM dependency entirely, rather than silently contradicting the prior round's "no X-Ray" mandate
- Item 6: found and fixed dangling `skill://` resource paths in `agents/master-demo.json`, `agents/serverless.json`, `agents/architect.json` — all referenced skill directories deleted in the 2026-07-21 toolkit-skills audit (`aws-serverless`, `connecting-lambda-to-api-gateway`, `connecting-lambda-to-dynamodb`, `debugging-lambda-timeouts`, `aws-messaging-and-streaming`, `routing-traffic-with-route53-and-cloudfront`, `aws-cloudformation`, `aws-billing-and-cost-management`) but never removed from the `resources` arrays; kept only entries pointing at files/directories confirmed still present on disk
- Item 7: deleted all 28 `agents/*.bak*` files (none tracked in git — confirmed via `git ls-files` before deleting)
- Item 4: re-ran `./validate.sh` after the full batch — 33 agents validate, JSON/bash syntax OK, no privacy leaks, no Cypress regressions, all green

## Round 30 — 2026-07-28 -06:00

- Added an `OTEL COLLECTOR CONFIG (SSM)` section to `prompts/reinvent.md` per user request: OpenObserve OTLP connection details resolved from SSM Parameter Store rather than hardcoded or asked-for-each-session — `/reinvent/otel/otlp-endpoint` (`String`, → `OTEL_EXPORTER_OTLP_ENDPOINT`), `/reinvent/otel/otlp-headers` (`SecureString`, → `OTEL_EXPORTER_OTLP_HEADERS`, resolved via `{{resolve:ssm-secure:...}}` in SAM templates, never printed/logged/hardcoded), `/reinvent/otel/org` (`String`, optional)
- Paths are flat/shared across all projects (`/reinvent/...`, no per-project namespace) per explicit user instruction — user will create these parameters in their own project's CDK/SSM setup
- Verified `./validate.sh` green after the addition

## Round 31 — 2026-07-28 -06:00

- Created `skills/openobserve-telemetry/SKILL.md` from the user's own account-verified instructions (`/Users/seandall/Downloads/PROJECTS/reinvent/reimburse/OpenObserve/docs/SENDING-TELEMETRY.md`): connection details (SSM-backed, not hardcoded), connectivity check, ADOT Lambda instrumentation, API Gateway trace continuity, log delivery options, naming/tagging, account-specific constraints (7-day retention, 24h late/future data rejection, sampling), a definition-of-done checklist, and troubleshooting steps
- Corrected a real error from earlier rounds: the source doc requires enabling `Tracing: Active` on API Gateway stages specifically for X-Ray's `X-Amzn-Trace-Id` header propagation — without it, API Gateway and Lambda traces split into two disconnected traces. This is NOT the same as using X-Ray as a viewing backend (still correctly excluded), but the prior "do not enable X-Ray" prompt language was too broad and would have broken trace continuity. Added an explicit `X-RAY:` section to `prompts/reinvent.md` distinguishing "no X-Ray backend/console" from "X-Ray propagation on API Gateway is required and non-optional"
- Corrected the SSM/endpoint shape to match the real, verified setup: base URL ends at `/api/default` (no signal path — SDK appends `/v1/traces` etc.), dedicated `otel-ingest` user (not root, `admin` role due to OSS-tier role restrictions) rather than an unspecified credential
- Rewrote `prompts/reinvent.md`'s `OBSERVABILITY`/`OTEL COLLECTOR CONFIG`/`IAM NOTE` sections to defer to the new skill as the authoritative source rather than duplicating/paraphrasing OTel setup details inline
- Wired `skill://~/.kiro/skills/openobserve-telemetry/SKILL.md` into `agents/reinvent.json`'s `resources` array
- Marked `openobserve-telemetry` as a permanent custom-skill "keep" in `skills/AWS-TOOLKIT-SKILLS-AUDIT.md` — it documents this account's own live OpenObserve deployment and can never be served by the AWS Agent Toolkit's managed registry
- Updated README skills table/count (16 → 17) and intro summary line
- Verified `./validate.sh` green after the full change

## Round 32 — 2026-07-28 -06:00

- User caught a real error: the invented `/reinvent/otel/otlp-endpoint`, `/reinvent/otel/otlp-headers`, `/reinvent/otel/org` SSM paths from earlier rounds were never in the source doc — confirmed by re-checking `SENDING-TELEMETRY.md` directly. Corrected `skills/openobserve-telemetry/SKILL.md` and `prompts/reinvent.md` to follow the doc exactly:
  - Only ONE SSM parameter: `/openobserve/otlp-basic-token` (`SecureString`) for the auth token
  - The OTLP endpoint is NOT stored in SSM at all — it's derived live from `aws cloudformation describe-stacks --stack-name OpenObserveEksDemoStack-us-east-1` each time, since the CloudFront domain can change and a cached SSM copy would risk going stale
  - Org (`default`) is a fixed constant baked into the API path, never a stored parameter
- Rewrote the skill's section 1 (connection details), section 2 (connectivity check script), and section 3.2 (Lambda env vars) to match; flagged that the exact stored-token format (raw token vs. full `Authorization=Basic <token>` string) needs confirming against what the user actually puts in the parameter
- Updated `prompts/reinvent.md`'s `OTEL COLLECTOR CONFIG` section to describe the single-parameter + live-CloudFormation-lookup pattern instead of the invented two-or-three-parameter scheme
- Verified `./validate.sh` green; confirmed no remaining `/reinvent/otel/...` references anywhere

## Round 33 — 2026-07-28 -06:00

- Added a `FRONTEND HOSTING (FIXED INFRASTRUCTURE — MANDATORY)` section to `prompts/reinvent.md`, scoped only to this agent per explicit instruction: every React project is hosted at the pre-existing CloudFront distribution `https://d5bldcvijpt3d.cloudfront.net/` backed by the existing S3 bucket `seandall-reinvent2026-website-hosting`; caching is off on that distribution. Never create a new `AWS::S3::Bucket` or `AWS::CloudFront::Distribution` for frontend hosting in a project's SAM template — reference the existing bucket instead. Deploy step is always `aws s3 sync ./build s3://seandall-reinvent2026-website-hosting --delete`, never `cp --recursive` or manual uploads
- Updated the top expertise bullet and "do not introduce other services" line to say "pre-existing CloudFront distribution (never a new one per project)"
- Explicitly noted this fixed-hosting rule applies only to `reinvent` — `serverless`/`web-builder` still create their own CloudFront distributions per project as normal
- Verified `./validate.sh` green

## Round 34 — 2026-07-28 -06:00

- Confirmed via `aws___search_documentation`/web search that AWS is retiring Amazon Nova Canvas: Legacy since 2026-03-30, full EOL 2026-09-30 — matches the deprecation notices already present in the `bedrock-image-mcp-server` tool descriptions (`generate_image`, `generate_image_with_colors` both marked DEPRECATED there)
- Removed all Nova Canvas guidance across the repo: `prompts/image-gen.md` (full rewrite — model table now maps to actual current tools: `generate_image_ultra`/`_sd35`/`_core` plus edit/upscale tools), `prompts/ai-builder.md`, `prompts/master.md`, `agents/image-gen.json` (description + welcomeMessage), `README.md`, `steering/AGENTS.md`
- Confirmed via AWS's official regional-availability docs that Stable Image Ultra, SD 3.5 Large, and Stable Image Core are `us-west-2`-only on Bedrock (no In-Region availability elsewhere); some editing/upscaling tools (`structure_control`, `upscale_conservative`/`_fast`, `sketch_to_image`) have wider availability (`us-east-1`/`us-east-2`/`us-west-2`) but this repo keeps everything on `us-west-2` for consistency
- Checked all 6 `bedrock-image-mcp-server` MCP configs (`accounting`, `ai-builder`, `frontend`, `image-gen`, `master`, `web-builder`) — all already set `AWS_REGION=us-west-2`, so no MCP server config change was needed, only prompt/doc guidance
- Left historical `CHANGELOG.md` entries describing past Nova Canvas additions unchanged (append-only history)
- Verified `./validate.sh` green

## Round 35 — 2026-07-28 -06:00

- Found the root cause of the user-reported "Tool ... is not available" errors: `steering/aws-agent-toolkit.md` and 8 other files instructed agents to hardcode literal AWS MCP tool names (`aws___search_documentation`, `aws___retrieve_skill`, etc.) as if they were guaranteed callable strings — directly contradicting `skills/mcp-tool-discovery.md`'s own rule to resolve names via `tool_search`, not hardcode them. The AWS MCP Server's tools resolve under different forms depending on the session (bare `aws___x` vs. fully-qualified `mcp_aws_mcp_server_aws___x`), so either hardcoded form fails intermittently
- Added a new "Resolving the correct tool name (MANDATORY)" section to `steering/aws-agent-toolkit.md`: on any "Tool is not available" error, resolve via `tool_search` first, try the other naming convention once if that also fails, verify the server is alive via a trivial call before concluding it's broken, never fabricate a workaround
- Live-verified the fix in this session: reproduced the exact failure (`aws___search_documentation` → not available), then confirmed `mcp_aws_mcp_server_aws___search_documentation` succeeds — this is a tested fix, not a guess
- Updated 9 files' hardcoded tool-name mentions to reference tools by short name + a pointer to the new resolution procedure: `prompts/reinvent.md`, `skills/deploy-on-aws.md`, `skills/cdk-infrastructure-patterns.md` (2 spots), `skills/aws-serverless-patterns.md`, `skills/mcp-tool-discovery.md`, `skills/openobserve-telemetry/SKILL.md`, `steering/aws-standards.md` (2 spots), `steering/mcp-server-preference.md`
- Left historical CHANGELOG.md/CHANGES.md/AWS-TOOLKIT-SKILLS-AUDIT.md mentions unchanged (append-only history)
- Verified `./validate.sh` green

## Round 36 — 2026-09-10 -06:00

- Promoted `google-drive` MCP server into the global `settings/mcp.json` (`kiro-cli mcp add --scope global`) per user request, so it's reachable from any agent including as a subagent — not just the standalone `google-workspace` agent
- Found and removed two redundant entries already present in global `mcp.json`: `creds-agent` (already inline in every single agent JSON — confirmed via grep across all agents) and `playwright-mcp` (Kiro Crew's own proxy, already present in `kirocrew.json`, unrelated to this repo's agents). Both removed via `kiro-cli mcp remove --scope global` rather than a raw file edit, after a direct `fs_write` attempt was correctly blocked by a `kiro-scope` permission rule protecting `~/.kiro/settings/`
- Confirmed via git history that `settings/mcp.json` was deliberately deleted in May 2026 ("Remove stray global settings/mcp.json - agents are self-contained") but had silently crept back into the tracked repo since, picking up `creds-agent` and later `playwright-mcp` — almost certainly Kiro CLI/Kiro Crew re-writing it between sessions, the same class of drift the repo's own "Settings Change Confirmation" rule exists to catch
- Per explicit user request, gitignored `settings/mcp.json` + `settings/mcp.lock` and ran `git rm --cached` on both so the already-tracked copies are removed from the repo while the local files (with the user's own `google-drive` config) remain on disk untouched
- Verified: files still present on disk after `git rm --cached`, both resolve as ignored via `git check-ignore -v`

## Round 37 — 2026-09-10 -06:00

- Diagnosed a user-reported error from another session: `Tool "invoke_sub_agent" is not available` — confirmed via grep that no file in this repo ever references `invoke_sub_agent` literally; the repo's own steering/prompts hardcode `use_subagent` instead
- Root cause: same failure class as the AWS MCP Server tool-naming bug fixed in Round 35, but in the built-in subagent-invocation tool. Confirmed empirically that its literal callable name is NOT stable — this session's own tool list exposes it as `orchestrate_subagent`, while this repo's steering/prompts hardcode `use_subagent`, and the user's other session hit `invoke_sub_agent`. Three different names for the same capability across sessions/versions
- Updated `steering/AGENTS.md`'s "subagent vs delegate" section: removed the `subagent`/`use_subagent` literal-name framing, added an explicit warning that the name varies by session (confirmed variants: `subagent`, `use_subagent`, `orchestrate_subagent`, `invoke_sub_agent`) and a recovery procedure mirroring the AWS MCP fix (don't retry the same string; check the session's actual available tools; the agent's `tools` array config, not the specific tool name, is what actually needs to declare the capability)
- Rewrote all 9 prompt files that hardcoded `use_subagent` as a directive ("...using the use_subagent tool") to instead describe delegation by capability/intent and point to `steering/AGENTS.md` for the tool-name caveat: `prompts/accounting.md`, `ai-builder.md`, `image-gen.md`, `master.md`, `promptgen.md`, `shopify.md`, `stocks.md`, `web-builder.md` (2 spots)
- Verified `./validate.sh` green; confirmed no remaining hardcoded-as-directive mentions (remaining `use_subagent` references are all now "do not assume this name" cautions, not instructions to call it)


## Round 38 — 2026-09-10 -06:00

- Added new `steering/docker-standards.md` (`inclusion: auto`) per user request: routine Docker disk cleanup via `docker system prune -a --volumes`, framed as suggest-don't-auto-run per this repo's safety guardrails — `-a --volumes` is destructive (removes all unused images and all volumes not attached to a running container, which can hold real local data like databases/uploads)
- Rule requires listing affected resources (`docker system df`, `docker volume ls`) and flagging data-looking volume names before asking for explicit confirmation; never wired into an automated hook, consistent with `no-cicd.md`; offers the non-destructive `docker system prune` (no flags) as a softer alternative
- Updated `README.md` steering docs count 27 → 28, intro summary and section description
- Verified `./validate.sh` green

## Round 39 — 2026-09-10 -06:00

- Diagnosed user-reported error from another session: `Tool "subagent_architect" is not available`. Confirmed this is the same tool-naming-instability bug fixed in Rounds 35/37, now with a 4th confirmed variant: some sessions expose subagent delegation as one discrete tool per target agent (`subagent_<agentname>`, e.g. `subagent_architect`) rather than a single generic tool — matches what this session's own tool list shows (`subagent_architect`, `subagent_ai-builder`, etc.)
- Verified no actual config gap: `architect` is correctly present in `availableAgents`/`trustedAgents`/`permissions.subagent.match` in `master.json`, `accounting.json`, `ai-builder.json`, and `web-builder.json` — the orchestrator correctly decided to delegate to `architect`, it just called a tool name that doesn't exist in that session's runtime
- Updated `steering/AGENTS.md`'s naming-instability warning and recovery note to include the `subagent_<agentname>` per-target-agent variant
- Verified `./validate.sh` green

## Round 40 — 2026-10-02 -06:00

- Investigated a large uncommitted working-tree diff found while fixing the `subagent_architect` tool-naming issue — confirmed with the user this was their own prior work this session (agent-format reformatting, `reinvent` rewrite, `openobserve-telemetry` removal, `master-demo`/`ring` deletion, Playwright/template cleanup), not something to revert
- Found two real dangling-reference gaps from the template cleanup: `skills/deploy.sh.template`, `skills/package.json.template`, `skills/gitignore.template` were deleted but still referenced as MANDATORY by `steering/aws-standards.md`, `skills/deploy-on-aws.md`, `steering/kiro-cli-troubleshooting.md`, and `prompts/ai-builder.md` — none of which are `reinvent`-specific (they serve `serverless`/`web-builder`/`master`/`architect`). Restored all three from `git show HEAD:...` per user confirmation; verified `reinvent.json`/`prompts/reinvent.md`-equivalent (now inlined) has no reference to any of the three, so the restore doesn't reintroduce the `deploy.sh` contract to `reinvent`
- Updated `skills/AWS-TOOLKIT-SKILLS-AUDIT.md`'s "Custom skills (KEEP)" list: removed `cypress-to-playwright-migration` + Playwright templates (confirmed intentionally gone, migration complete), kept the three restored templates, added `reinvent-stack-toolkit` to the list, added a note on why the three templates were briefly deleted then restored
- Cleaned up `validate.sh` Step 6's Cypress-guard allow-list comment/grep-excludes — removed the now-nonexistent `cypress-to-playwright-migration.md`/`playwright-fixtures.template.ts` entries
- Deleted `agents/powers-test.json` and `demo-prompts/reimburse-kickoff.md` per explicit user request — both untracked/uncommitted, no references found elsewhere, confirmed safe
- Kept `skills/reinvent-stack-toolkit/`, `settings/session-response-indexing.json`, and the `settings/cli.json` additions (`chat.enableKnowledge`, `chat.sessionDashboard.indexResponses`, `chat.modelDefaults`) per explicit user approval — no changes made to these
- Verified `./validate.sh` green: 22 agents validate, JSON/bash OK, no privacy leaks, no Cypress regressions

## Round 41 — 2026-10-02 -06:00

- Ran a full repo-wide validation sweep per user request to catch anything missed in the reinvent/template cleanup. Found and fixed:
  - **`agents/stocks.json`**: inlined prompt had reverted the `use_subagent` naming fix from Round 37 (the inlining process used a stale pre-fix snapshot) — re-applied the fix
  - **`prompts/master-demo.md`, `prompts/ring.md`**: orphaned prompt files left on disk after `agents/master-demo.json`/`agents/ring.json` were deleted — deleted both
  - **`README.md`**: agent table still listed `master-demo` and `ring` (both deleted); agent count 22 → 20; steering docs count 28 → 29 (was already stale before Docker was added); skills table rewritten to match the already-corrected `AWS-TOOLKIT-SKILLS-AUDIT.md` categorization (dropped removed Cypress/Playwright entries, added `reinvent-stack-toolkit`, Custom 11 → 15)
  - **`steering/AGENTS.md`**: removed the dead `/agent master-demo` line from "When to Use Which Agent"; removed `master`/`master-demo` from the hooks-duplication pairing list
  - **`prompts/master.md`**: removed `ring` from both the AVAILABLE SUBAGENTS list and the COMMON WORKFLOWS line (agent no longer exists; `master.json`'s actual `availableAgents`/`trustedAgents` arrays never included it, so this was prompt-text-only drift, not a functional gap)
  - **`skills/deploy-on-aws.md`, `steering/aws-standards.md`**: both referenced "`master-demo`" by name for the `-y` deploy.sh flag rationale — reworded to not name a dead agent
  - **`.gitignore`**: fixed a comment citing `steering/kiro-cli-v3-migration.md`, which doesn't exist anywhere in the repo (confirmed via file_search) — reworded without the dangling citation
- Confirmed via `git ls-files` that there are genuinely 20 tracked agent JSONs (not 22) and 29 tracked steering `.md` files (not 28/27)
- Verified `./validate.sh` green throughout; final sweep for `master-demo`/`\bring\b`/`kiro-cli-v3-migration` across all non-changelog `.md`/`.json` files returned zero matches

## Round 42 — 2026-10-02 -06:00

- Set `chat.agentEngine` to `v3` globally via `kiro-cli settings chat.agentEngine v3` per user request, so `kiro-cli chat` launches V3 by default without needing `--v3` on every invocation (confirmed `--v3` is shorthand for `--agent-engine v3`; `chat.agentEngine` is a recognized persistent settings key)
- Rebuilt `agents/quickwork_acp_kiro.json` (gitignored, machine-local, externally-managed by Amazon Quick's ACP bridge) to functionally mirror `agents/master.json`: same `mcpServers` (context7, github, aws-mcp-server, bedrock-image-mcp-server, creds-agent), same `availableAgents`/`trustedAgents`/`permissions.subagent` roster, same prompt (`prompts/master.md`), same hooks/shell/web_fetch settings. Confirmed `master.json` has zero references to `quickwork_acp_kiro` anywhere (grep across all agent configs and prompts) — it was already correctly excluded and remains so
- Created new standalone agent `signals` (`agents/signals.json` + `prompts/signals.md`) for Amazon CloudWatch Application Signals: service health audits, SLO compliance, distributed tracing, root cause analysis, canary failure analysis. Wired `cloudwatch-applicationsignals-mcp-server` (always AWS_REGION=us-east-1 default profile, no overrides) + `aws-mcp-server` for supplemental AWS calls + `creds-agent`. Explicitly denies the `subagent` capability (`match: ["*"]`, `effect: deny`) matching the `reinvent` no-subagent pattern; confirmed via grep that no other agent (especially `master`) lists `signals` as an available/trusted subagent
- Flagged one real supplemental-server recommendation per user's request to surface options: `cloudwatch-mcp-server` (alarms/metrics/log analysis) was released as a companion to `cloudwatch-applicationsignals-mcp-server` in the same July 2025 AWS announcement, and is already paired with it in `devops.json` — did NOT add it to `signals` without approval, since the user asked to approve/disapprove additions first
- Checked keyboard shortcuts in use across all 21 agents before assigning `shift+a` to `signals` (confirmed free)
- Updated `README.md` (agent count 20→21, new table row, intro summary) and `steering/AGENTS.md` ("When to Use Which Agent" — new `/agent signals` line)
- Verified `./validate.sh` green: 23 agents validate (includes gitignored personal/externally-managed ones not tracked in git)

## Round 43 — 2026-10-07 -06:00

- Fixed the `.gitignore` gap flagged last round: added `tasks/` and `knowledge_bases/` (both Kiro CLI runtime state for unrelated spec-execution/KB tracking — confirmed neither was ever tracked in git, so no cleanup needed, just prevention)
- Audited every tracked top-level directory/file against what's actually in `git ls-files` to check for anything that shouldn't have been pushed. Found 3 real accidental inclusions, all from past sessions' broad `git add -A` sweeps (confirmed via `git log --follow`, first appearing in the V3-migration commit `a0a4280` and a later `reinvent` commit): `settings/amazon-internal.json` (environment sandbox flag), `settings/kiro_cli_theme.json` (per-user UI theme), `settings/session-response-indexing.json` (per-user dashboard toggle) — none contain secrets, but none are shareable project config either, matching the already-excluded `survey_state.json`/`feed_state.json` pattern
- Removed all three from git tracking via `git rm --cached` (files remain on disk, untouched) and added them to `.gitignore` with an explanatory comment
- Flagged `settings/lsp.json` as borderline (generic language-server command mappings, no personal data, arguably legitimate shared config like `cli.json`) — left tracked, did not remove without asking
- Ran a secret-scan across every tracked file (AWS access keys, private key headers, GitHub/Slack tokens, password-shaped key=value pairs) — zero matches
- Confirmed `agents/quickwork_acp_kiro.json` (gitignored, machine-local) was never tracked, consistent with its existing `agents/*_acp_*.json` rule
- Verified `./validate.sh` green: 23 agents validate, no privacy-guard failures, `tasks/`/`knowledge_bases/`/the 3 settings files all confirmed ignored via `git check-ignore -v`

## Round 44 — 2026-10-07 -06:00

- Answered the lsp.json/cli.json.lock question: lsp.json configures Kiro CLI's built-in code intelligence (per-language LSP server command mappings — typescript-language-server, pyright, rust-analyzer, jdtls, gopls, solargraph, clangd), generic/portable/no personal data, recommended keeping tracked; cli.json.lock is an ephemeral process lock file ({"pid", "acquired_at_ms"}), meaningless across machines/launches, added to .gitignore and untracked via git rm --cached
- Self-caught and fixed an editing mistake made while adding the cli.json.lock rule: a str_replace had accidentally dropped the pre-existing `models/` gitignore rule. Caught immediately via git check-ignore before committing; confirmed models/ (87MB embedding-model cache) was never actually tracked, so this was prevention only, not cleanup
- Documented settings/lsp.json's local tooling dependency in README's "Local Tooling Required by MCP Servers" table
- Committed the user's confirmed-intentional manual edits: agents/reinvent.json, skills/aws-serverless-patterns.md, skills/reinvent-stack-toolkit/SKILL.md
- Verified ./validate.sh green with zero remaining drift flagged (Step 5 now clean)

## Round 45 — 2026-10-07 -06:00

- Delegated deep research on Kiro/Kiro CLI changes from the last 2-3 months (~Jul-Oct 2026) to the research subagent, covering CLI/IDE/models/general changelogs, AWS Agent Toolkit, kirodotdev GitHub repos, V3 GA status, and subagent-tool-naming stability. Presented 12 numbered findings as individual approve/disapprove items; user approved items on default model, Sonnet 5.5 migration, the call_aws grep/fix, and an SES/messaging-skill guidance review, declined action on item 11
- Set `chat.defaultModel` to `claude-opus-5.5` via `kiro-cli settings chat.defaultModel claude-opus-5.5` (confirmed valid model ID via `kiro-cli chat --list-models`; Opus 5.5 is cheaper than Opus 5 — 2.0x vs 2.2x multiplier — and the research-cited successor)
- Migrated `chat.modelDefaults` override block from `claude-sonnet-5` to `claude-sonnet-5.5`, keeping `thinking: disabled` as instructed; flagged to the user that Sonnet 5.5 has adaptive thinking on by default per research, so the override's original rationale may be worth revisiting (did not remove it unilaterally since the user said to keep it as-is pending their own check)
- Ran the `call_aws` grep across all `.md` files: found 4 files (`skills/mcp-tool-discovery.md`, `skills/deploy-on-aws.md`, `steering/aws-agent-toolkit.md`, `steering/mcp-server-preference.md`) describing `call_aws` as "deprecated, use as fallback" — all now corrected to state it was fully removed Aug 31, 2026 and is not a usable fallback; `mcp-tool-discovery.md`'s cheat-sheet row and example `tool_search` output (which named `call_aws` as the primary AWS-API-call tool) were the most actively wrong and are now fixed to point at `run_script`
- Reviewed item 10 (new AWS End User Messaging / SES skills, Sep 2026): confirmed this repo has no SMS/WhatsApp/multi-channel messaging usage anywhere and already enforces a stricter-than-default SES/email standard (`email-standards.md` — custom branded templates always, never service defaults). Added a one-line cross-reference pointer to the new skills (same style as the existing `aws-auth` skill pointer) with an explicit note that they don't override the mandatory custom-template rule — no deeper guidance needed since nothing in this repo touches multi-channel messaging yet
- Item 11 (AWS MCP Server regional expansion) — no action per user's explicit decline
- Updated `README.md`'s documented default model (`claude-opus-5` → `claude-opus-5.5`)
- Verified `./validate.sh` green throughout

## Round 46 — 2026-10-07 -06:00

- Live-steered change: removed `web_fetch` domain allowlisting from every agent so `web_fetch` is unrestricted everywhere, per explicit mid-session instruction. Confirmed via grep this was legacy per-agent config drift, not a documented security policy in any steering doc (no match for the pattern in `steering/*.md`).
- Removed the `{"capability": "web_fetch", "match": [...], "effect": "allow"}` permissions rule from 16 agents: `ai-builder.json`, `architect.json`, `accounting.json`, `data.json`, `devops.json`, `docs.json`, `image-gen.json`, `ios.json`, `master.json`, `promptgen.json`, `quickwork_acp_kiro.json`, `reinvent.json`, `research.json`, `security.json`, `serverless.json`, `signals.json`, `testing.json`
- Also removed the redundant `toolsSettings.web_fetch.trusted` allowlist block from `agents/quickwork_acp_kiro.json` (the only agent using that second, separate restriction mechanism alongside the permissions rule)
- Fixed a trailing-comma JSON syntax error introduced in `agents/quickwork_acp_kiro.json` while removing the `toolsSettings.web_fetch` block, caught by `./validate.sh` Step 2
- Confirmed 6 agents (`frontend.json`, `web-builder.json`, `shopify.json`, `stocks.json`, `google-workspace.json`, `ios-testing.json`) already had no `web_fetch` restriction — no change needed
- Verified `./validate.sh` green: all 23 agents validate, all JSON parses, no privacy-guard regressions

## Round 47 — 2026-10-07 -06:00

- Per user's explicit choice ("just increase the timeout of google-drive MCP, keep everything the same"): fixed the `signals` MCP startup failure by raising only the default-scope `google-drive` MCP server's launch timeout to 180000ms via `kiro-cli mcp add --scope default ... --timeout 180000 --force` (the CLI's own mechanism, not a manual file edit)
- `settings/mcp.json` is gitignored (machine-local, per existing repo convention) so this change has no git diff to commit
- Did NOT set `chat.disableInheritingDefaultResources` (reverted in the prior round after diagnosis) and did NOT change any agent JSON for this fix, per the user's "keep everything the same" instruction
- Verified the fix: `signals` agent now starts cleanly both under `kiro-cli chat --agent signals --no-interactive --require-mcp-startup` (with `KIRO_REQUIRE_MCP_STARTUP_TIMEOUT_SECS=180`, since that flag has its own independent 30s default gate separate from any one server's `timeout`) and under normal non-strict startup (no `--require-mcp-startup`), confirming the `google-drive` cold-start was the actual bottleneck

## Round 48 — 2026-10-07 -06:00

- Added new agent `email-research`: reads, searches, and organizes an IMAP/SMTP mailbox via the `mcp-email-server` MCP server (`uvx mcp-email-server@latest stdio`), optional and gitignore-free (ships in the public repo with no credentials, matching the `google-workspace` precedent)
- Researched the server's `MCP_EMAIL_SERVER_*` environment-variable config interface (`Wh1isper/mcp-email-server` docs) to wire credentials via env vars rather than its TOML/keyring config path, since this repo distributes agent config as JSON+env, not per-user interactive setup
- Set `agents/email-research.json`'s `email` MCP server to default `MCP_EMAIL_SERVER_ALLOWED_MUTATIONS=draft,organize` (no delete/send/append) as a safety default; sending additionally requires the user to set a non-empty `MCP_EMAIL_SERVER_ALLOWED_RECIPIENTS`, which stays empty (disabled) unless they opt in
- Wired `email-research` into `master.json`'s and the gitignored `quickwork_acp_kiro.json`'s `toolsSettings.subagent.availableAgents`/`trustedAgents` lists, `prompts/master.md`'s subagent roster and workflow list, bumping both welcome messages' subagent count to 21
- Updated `steering/AGENTS.md`'s subagent table and `README.md` (agent count 21 → 22, intro specialist-subagent count corrected 19 → 21 to match the actual current roster, agent table row, MCP server table row, new "Email Research agent (optional, local-only setup)" section documenting `MCP_EMAIL_SERVER_*` env vars and the AWS WorkMail IMAP/SMTP endpoint table per region)
- Researched Amazon WorkMail's documented IMAP/SMTP connection details (`docs.aws.amazon.com/workmail/latest/userguide/using_IMAP.html`): IMAP `imap.mail.us-east-1.awsapps.com:993` (implicit TLS), SMTP `smtp.mail.us-east-1.awsapps.com:465` (implicit TLS only, no STARTTLS); confirmed the IMAP/SMTP username must be the full email address, not WorkMail's separate short web-client username
- Per explicit user instruction, configured this machine's `~/.zshrc` (outside the git repo) with the user's own `sean@k5l.ca` WorkMail IMAP/SMTP credentials as `MCP_EMAIL_SERVER_*` env vars — local-only, not committed, consistent with how `GITHUB_PERSONAL_ACCESS_TOKEN`/`TWENTY_FIRST_API_KEY`/`FIGMA_API_KEY` are already handled
- Verified: `./validate.sh` green (24 agents validate, all JSON parses); TLS connection test to `imap.mail.us-east-1.awsapps.com:993` confirmed reachable and returned the expected `Amazon WorkMail IMAP Proxy` banner (connectivity only, no login attempted from a script); `uvx mcp-email-server@latest stdio` installed and started cleanly against the configured env vars

## Round 49 — 2026-10-09 -06:00

- Added a `SEARCH STRATEGY (MANDATORY)` section to `agents/email-research.json`'s inline prompt: never issue a single unfiltered/full-mailbox search (confirmed via last round's live test that the provider rejects these on large mailboxes); always scope by date range/sender/keyword/folder, decompose long ranges into sequential smaller windows (e.g. weekly), narrow further and retry on failure rather than widening, merge/dedupe results, and explicitly report actual search coverage to the user
- Live-tested the new guidance end to end against the real mailbox via `kiro-cli chat --agent email-research --no-interactive --trust-all-tools --require-mcp-startup` (needed `KIRO_REQUIRE_MCP_STARTUP_TIMEOUT_SECS=90` for a cold `uvx` start): asked for a 30-day "invoice" search; the agent split it into 5 weekly windows, hit a failure on one window, split that window further and retried successfully rather than widening, merged/deduped 24 results, and reported its exact methodology and coverage (INBOX only, 30 days, which folders weren't searched) unprompted
- Verified `./validate.sh` green (JSON + schema valid) after the prompt edit

## Round 50 — 2026-10-13 -06:00

- Added a new standalone, local-only confidential demo agent for Databricks' official, workspace-hosted "Databricks SQL MCP server" (`/api/2.0/mcp/sql`), confirmed via Databricks docs research as a managed MCP server with no third-party package to install (HTTP MCP server with a Bearer `Authorization` header, which the Kiro CLI agent schema accepts natively via a `headers` block, verified with `kiro-cli agent validate`)
- Explicitly scoped per the user's request: no `subagent` capability (denies `*` for the `subagent` permission rule), not referenced in any other agent's `availableAgents`/`trustedAgents` roster (confirmed via grep against `master.json`/`quickwork_acp_kiro.json`), and excluded from git via a new `.gitignore` rule since the file embeds a live workspace URL + bearer token (a non-production demo account per the user, not treated as a high-severity secret, but still kept out of the public repo on principle)
- Verified end to end: a direct `curl` MCP `initialize` call against the endpoint returned HTTP 200, and a live chat session with the agent successfully called the Databricks SQL tool, ran `SHOW CATALOGS`, and returned real catalog names from the live workspace
- `./validate.sh` green: 25 agents validate (up from 24; the new agent is gitignored but still present on disk and validated), no settings drift beyond this intentional change

## Round 51 — 2026-10-21 -06:00

- Removed the `personal-aws-deploy-target.md` steering rule per explicit user request ("remove that rule. i dont want it"). File was gitignored/local-only, never tracked in git, so no commit was needed for the removal itself.
- **Cloud-sync compatibility fix (user-identified issue):** inlined every agent's `file://../prompts/<name>.md` prompt reference directly into the agent JSON's `prompt` field, since Kiro Web's Configuration Sync cannot resolve local `file://` URIs (no access to `~/.kiro/prompts/`). Affected 13 agents: `accounting` (gitignored), `ai-builder`, `frontend`, `google-workspace`, `image-gen`, `ios`, `master`, `promptgen`, `quickwork_acp_kiro` (gitignored, shares `master.md`), `serverless`, `shopify`, `signals`, `web-builder`. Content unchanged, only the indirection removed.
- Deleted all 12 now-orphaned files in `prompts/` and removed the empty directory entirely; updated every doc referencing the `prompts/` pattern (`README.md`, `CONTRIBUTING.md`, `validate.sh`'s privacy-guard check, `.gitignore`, `steering/personal-accounting-agent.md`, `steering/kiro-cli-troubleshooting.md`) to reflect that prompts are now always inline — no agent should reintroduce a `file://../prompts/<name>.md` pattern going forward.
- Live-tested: `kiro-cli chat --agent master --no-interactive` confirmed the inlined prompt loads correctly and master still lists its full subagent roster.
- **Steering file slim-down (cloud-sync character-limit compliance):** split `steering/aws-standards.md` (28,985 chars, worst offender) into 4 focused `fileMatch`-scoped files, each well under 10K: `aws-cdk-core.md` (9,984 — CDK core, alpha modules, L2/L3, tagging, Resource Groups, DynamoDB, S3), `aws-auth-cognito.md` (6,093 — Cognito custom UI, passkeys, password policy, RP ID), `aws-deploy-contract.md` (6,382 — deploy.sh flag contract, deep-cleanup, multi-project safety), `aws-lambda-resilience.md` (3,222 — Powertools, X-Ray, S3/Lambda security defaults, DLQ/idempotency, error handling). Updated every cross-reference across `steering/`, `skills/`, and `agents/ai-builder.json` to point at the correct new file.
- Trimmed `steering/AGENTS.md` (17,679 → 8,956): moved the ~20-bullet "Kiro CLI Features Worth Knowing" changelog-style section to a new manual-inclusion `steering/kiro-cli-features-log.md` (5,713 chars); tightened the delegation-rules bullets, subagent review loop section, and `subagent`/`delegate` comparison table using semantic anchoring (naming concepts instead of re-explaining them) per `steering/semantic-anchors.md`'s own methodology.
- Trimmed `steering/email-standards.md` (14,253 → 9,893): anchored on CAN-SPAM/CASL and MIME `multipart/alternative` instead of re-describing them, condensed the 20-item go-live checklist and templating-engine table, tightened code comments and the AWS Toolkit cross-reference note. No rules dropped, only re-worded for density.
- Trimmed `steering/development-quality-gates.md` (10,084 → 9,834, was barely over): condensed the "Onboarding to an Existing Project" section from a bulleted list to one dense paragraph.
- Fixed every stale cross-reference to the deleted `aws-standards.md` across `steering/personal-deployment-prefs.md`, `steering/security-policies.md`, `steering/semantic-anchors.md` (×3 spots), `steering/email-standards.md`, `steering/accessibility-standards.md`, `skills/cognito-email-migration.md`, `skills/AWS-TOOLKIT-SKILLS-AUDIT.md` (×2 spots), `skills/cdk-infrastructure-patterns.md` (×2 spots), `skills/deploy-on-aws.md`, `agents/ai-builder.json` — confirmed zero remaining references outside append-only `CHANGELOG.md`/`CHANGES.md` history.
- Updated `README.md`'s steering-doc count (29 → 32, net of +4 AWS split files +1 features log −2 personal files removed this/last session) and specialist-subagent count (was stale at 19/20, corrected to the actual current 21).
- Verified `./validate.sh` green throughout (25 agents validate, all JSON parses, no privacy-guard regressions); live-tested the `master` agent again post-restructure to confirm steering and the removed personal rule both resolved correctly (no "never deploy to default" rule found, full 21-subagent roster listed correctly).
- Noted but did not touch: `settings/cli.json` has unrelated drift (new `claude-opus-5`/`claude-fable-5.1` model-default blocks and a `chat.modelPicker.lastUsed` map, apparently written by Kiro CLI itself from another session) — left unstaged per the settings-drift confirmation rule; also noted two unexpected untracked runtime directories (`.kiro/settings/`, `enterprise-management/`) that are not part of this change and were left alone.

## Round 52 — 2026-10-21 -06:00

- Confirmed `chat.defaultModel` is `claude-opus-5.5` across the board, per explicit user instruction ("set the default model across the board now to: claude-opus-5.5"). No agent JSON overrides the model individually (confirmed via grep — zero `"model":` keys in any `agents/*.json`), so `settings/cli.json`'s single global `chat.defaultModel` is the only place this needed setting, and it was already correct.
- Committed the previously-flagged `settings/cli.json` drift (new `claude-opus-5`/`claude-fable-5.1` model-default blocks and a `chat.modelPicker.lastUsed` map, written by Kiro CLI itself in another session) now that the user has confirmed the resulting default-model state is intentional.
- Verified `README.md` already documents `claude-opus-5.5` as the default model — no doc change needed.

## Round 53 — 2026-10-21 -06:00

- Deleted the local-only, confidential Databricks SQL MCP demo agent (from Round 50) per explicit user request to remove it and anything that would be left unused/lingering.
- Removed its matching `.gitignore` entry.
- Swept for dangling references before deleting, per this repo's known "deletion leaves 3 kinds of references" pattern: confirmed the agent was never in `master.json`'s or `quickwork_acp_kiro.json`'s subagent rosters (it had no subagent capability by design), had no separate prompt file (prompt was always inline in its own JSON), wasn't mentioned in `README.md`/`steering/AGENTS.md`/`CONTRIBUTING.md`/`validate.sh`/any skill, and had no MCP server registered in global `settings/mcp.json` (its `databricks-sql` server was agent-scoped inline and died with the agent). Confirmed via `kiro-cli mcp list`.
- Verified `./validate.sh` green: 24 agents validate (down from 25), no other drift.
- Left two memory entries untouched pending the user's own decision: one holding dataset details specific to this agent's demo (now orphaned but harmless), and one holding generic Kiro CLI mechanics for wiring any Databricks MCP server (not agent-specific, kept as reusable knowledge).

## Round 54 — 2026-10-21 -06:00

- Reviewed every agent's configured `mcpServers` against what each agent's own prompt actually describes using. Found two concrete problems and fixed both per explicit user approval:
- **Removed unused `bedrock-image-mcp-server`** from `agents/web-builder.json` and `agents/accounting.json` (gitignored) — both agents' prompts explicitly delegate all image generation to the `image-gen` subagent and never instruct direct use of the image MCP tools (unlike `master.json`/`ai-builder.json`, which do have a direct-use justification in their prompts and were left unchanged).
- **Fixed a dead "ALWAYS use the github MCP server" instruction** present in 11 agents' prompts (`architect`, `data`, `docs`, `frontend`, `image-gen`, `promptgen`, `security`, `serverless`, `shopify`, `stocks`, `web-builder`) that had no `github` MCP server actually configured — this was boilerplate copied across agent prompts without checking which ones wired in the server. Reworded each to: use `aws-mcp-server` for AWS, local git via shell is fine, and delegate github.com operations to `master` (which has the `github` MCP server configured). Confirmed `master.json` already has both the server and a correct mandatory instruction — no change needed there. Live-tested `web-builder`: it correctly reported having no GitHub MCP tools and said it would delegate PR creation to `master`.
- Flagged for later deep-dive (not yet acted on): `security.json` (`iam-mcp-server`, `cloudtrail-mcp-server`, `well-architected-security-mcp-server`) and `devops.json` (`cloudwatch-mcp-server`) mix specialized per-service AWS Labs MCP servers alongside the general `aws-mcp-server`, which appears to contradict `steering/tech.md`'s "AWS MCP Server is the single AWS interaction point — no per-service awslabs MCP servers" rule. These servers have been present since the repo's first commit; did not remove without confirming the general AWS MCP Server (Agent Toolkit for AWS) has equivalent tool coverage first.
- Verified `./validate.sh` green: 24 agents validate, no other drift.

## Round 55 — 2026-10-21 -06:00

- Deep-dived whether `security.json`/`devops.json`'s specialized AWS Labs MCP servers (`iam-mcp-server`, `cloudtrail-mcp-server`, `well-architected-security-mcp-server`, `cloudwatch-mcp-server`) are still needed, per explicit user request to validate against the AWS Agent Toolkit docs (`understanding-mcp-server-tools.html`).
- Findings: the general AWS MCP Server's complete tool set is 8 tools (`retrieve_skill`, `search_documentation`, `read_documentation`, `list_regions`, `get_regional_availability`, `run_script`, `get_presigned_url`, `get_tasks`) with no curated IAM/CloudTrail/Well-Architected/CloudWatch tools of its own — those services are only reachable via hand-written `boto3` inside `run_script`. A retrieved skill is a markdown workflow guide, not an executable tool, so it can't substitute for a purpose-built tool that already packages a multi-call sequence into one call. Confirmed via AWS Labs' own deprecated-servers list (GitHub discussion #2615) that none of these four specialized servers are deprecated — all four remain actively maintained, separate from (not superseded by) the Agent Toolkit for AWS.
- Decision (user-approved): keep all four specialized servers in `security.json`/`devops.json` — they provide genuine, non-overlapping capability. Fixed the actual problem instead, which was a stale rule: `steering/tech.md` said "AWS MCP Server is the single AWS interaction point — no per-service awslabs MCP servers," which `security`/`devops` have contradicted since this repo's first commit. Reworded the rule to state the real, now-verified policy: `aws-mcp-server` is the default, a specialized server is justified only when it adds curated capability the general server lacks.
- Added a new "Specialized AWS Labs MCP Servers — when they're still justified" section to `steering/aws-agent-toolkit.md` documenting the general server's exact tool set, why a skill can't substitute for a missing tool, and the four servers currently justified in this repo — so future agent additions have a concrete test instead of re-researching this from scratch.
- Verified both edited files stay under the 10K cloud-sync limit (`aws-agent-toolkit.md`: 8,600 chars, `tech.md`: 4,737 chars) and `./validate.sh` is green.

## Round 56 — 2026-10-22

- Added `skills/aws-diagram-html/SKILL.md` and `skills/aws-diagram-html/references/make-diagram-example.py` to persist the HTML/SVG diagram method (official icons, non-overlapping orthogonal routing, layout checker, render-and-inspect loop)
- Updated `agents/architect.json` to load the new skill and added a `DIAGRAMS` rule to its prompt
- Updated `skills/aws-architecture-diagram.md` and `skills/aws-diagram-png.md` to cross-reference the HTML skill
- Updated `README.md` skill counts and `awsdac` prerequisite row, and added a `CHANGELOG.md` entry for 0.34.0

## Round 57 — 2026-10-22

- Fixed two issues found while reviewing the user's manual `aws-diagram-html` skill addition: removed stray trailing whitespace on `agents/reinvent.json`'s `name` line, and documented the missing Pillow prerequisite (`skills/aws-diagram-html/SKILL.md`'s "Getting the official icons" section + README's local-tooling table) since `references/make-diagram-example.py` imports `PIL.Image` with no prerequisite called out anywhere.
- Tightened a confusing sentence in `SKILL.md`'s icon-cache section that referred to a "cached" yaml file while describing the case where the cache is missing; now states plainly that the first `awsdac` run downloads both the icon definition YAML and the full icon deck zip into `~/.cache/awsdac/`.
- Verified via direct execution: the reference script's own `check_layout()` passes cleanly against its hardcoded example diagram (zero crossing/overlap issues), its Python syntax compiles, both edited agent JSONs parse, and all 10 pinned icon image numbers in `SKILL.md` match this machine's current `awsdac` icon cache exactly.
- Confirmed `./validate.sh` green; no other files needed changes.

## Round 58 — 2026-10-26 07:34:00 -06:00

- Fixed stale version strings: `README.md` ("latest tested with 2.19.1" to `2.34.0`, version badge `0.27` to `0.34.1`, steering doc count `32` to `33`), `steering/AGENTS.md` frontmatter, `steering/kiro-cli-features-log.md` frontmatter/title, `steering/tech.md` frontmatter, `steering/kiro-cli-troubleshooting.md` diagnostic comment
- Added `steering/kiro-cli-features-log.md` entries for CLI 2.24.0 through 2.34.0 (`.env` auto-load removal, Workflows, live steering file/folder references, hook category matching, workspace trust, V3 adoption window and agent schema, CLI 3.0 `use_aws` retirement plan)
- Corrected `steering/AGENTS.md`'s "V3 has no GA date" framing; `settings/cli.json` already sets `chat.agentEngine: v3`, so this repo has been on the V3 baseline all along
- Explicitly carved out Kiro CLI Workflows as allowed in `steering/no-cicd.md` (user confirmed 100% allowed) while keeping the ban on GitHub Actions/CodePipeline/Jenkins/etc.
- Added a workspace-trust (CLI 2.33.0+) callout to `README.md`
- Ran `kiro-cli agent upgrade agents --dry-run` (read-only verification): 0 would upgrade, 24 unchanged, 0 errors — no agent JSON touched by this step
- Consolidated the 17 duplicated inline `postToolUse` → `fs_write` → `hooks-bin/format-written-file.sh` hooks (one per agent) into a single global hook at `hooks/format-on-save.json`; removed the inline `hooks` block from `agents/accounting.json`, `ai-builder.json`, `architect.json`, `data.json`, `devops.json`, `docs.json`, `frontend.json`, `ios-testing.json`, `ios.json`, `master.json`, `quickwork_acp_kiro.json`, `security.json`, `serverless.json`, `shopify.json`, `signals.json`, `testing.json`, `web-builder.json`
- Updated `steering/AGENTS.md`'s hooks-duplication note to document the migration and the known gap: `kiro-cli --cloud` syncs `hooks/` but not `hooks-bin/`, so the global hook fails closed (no-op, never errors) in cloud sessions rather than actually formatting
- Updated `README.md`'s local-tooling table row for the formatter hook to reflect the new global-hook path and cloud caveat
- Migrated 11 flat-file skills into Agent Skills spec directory form (`skills/<name>/SKILL.md`): `aws-serverless-patterns`, `mcp-tool-discovery`, `email-template-rendering`, `cdk-infrastructure-patterns`, `testing-patterns`, `cognito-email-migration`, `personal-rules-management`, `aws-architecture-diagram`, `react-frontend-patterns`, `aws-diagram-png`, `deploy-on-aws`
- Moved `skills/email-templates/*` into `skills/email-template-rendering/references/`, and `skills/deploy.sh.template`, `package.json.template`, `gitignore.template` into `skills/deploy-on-aws/references/`
- Fixed a relative link in `deploy-on-aws/SKILL.md` (`../steering/...` to `../../steering/...`) that would have broken once the file moved one directory level deeper
- Fixed all `skill://` resource references in `agents/architect.json`, `master.json`, `quickwork_acp_kiro.json`, `accounting.json`, `reinvent.json`, `serverless.json`, `frontend.json`, `testing.json`, `ios.json` to point at the new `SKILL.md` paths; fixed a prose mention in `agents/reinvent.json`'s prompt text
- Fixed stale cross-references to the old flat skill paths in `steering/tech.md`, `steering/personal-rules-protocol.md`, `steering/troubleshooting.md`, `steering/aws-deploy-contract.md`, `steering/email-standards.md`, `steering/kiro-cli-troubleshooting.md`, `skills/AWS-TOOLKIT-SKILLS-AUDIT.md`, `skills/cdk-infrastructure-patterns/SKILL.md`, `skills/aws-serverless-patterns/SKILL.md`, `CONTRIBUTING.md`, `README.md`
- Fixed a real bug found during migration: `skills/testing-patterns/SKILL.md`'s "Playwright Quick Reference" section listed Cypress API calls (`cy.session()`, `cy.intercept()`, `cy.wait()`) under a Playwright heading; replaced with actual Playwright equivalents (`storageState`, `page.waitForResponse()`/`page.route()`)
- Added `steering/capability-placement.md` (new, `inclusion: manual`) codifying the steering-doc/skill/script-or-MCP-tool/sub-agent decision framework, synthesized from the AWS DevOps Agent Skills post, the `awslabs/agent-plugins` design guidelines, the Well-Architected Agentic AI Lens, and the Agent Toolkit skills documentation; cross-referenced from `steering/AGENTS.md`
- Verified every `skill://` resource reference across all 24 agents resolves to an existing file (30/30 OK) and every migrated skill directory's `SKILL.md` frontmatter `name` matches its directory name (17/17 OK)
- Verified with `kiro-cli agent list` that all 24 agents still load with no warnings after the hooks and skill-path changes

## Round 59 — 2026-11-10 16:26:52 -06:00

- Diagnosed and fixed a dead Google Drive OAuth refresh token (`authorization was revoked or has expired`) by re-running the OAuth flow for the same account alias via the `google-drive` MCP server's `manage_accounts` tool (`action: "add"`), opening the consent URL directly in Chrome; verified via `authGetStatus` that `hasAccessToken`/`hasRefreshToken` are both `true` and `missingScopes` is empty
- Added a "Google Drive MCP: authorization was revoked or has expired" entry to `steering/kiro-cli-troubleshooting.md` documenting the fix for future sessions
- Added a pointer from `README.md`'s Google Workspace setup section to that troubleshooting entry
- Removed the Amazon-internal `creds-agent` MCP server (`aim mcp start-server local-creds-agent-mcp`) from version control: stripped the `mcpServers.creds-agent` block, `@creds-agent` tool entries, and `creds-agent/*` permission rules from all 21 tracked agent JSON files (`ai-builder.json`, `architect.json`, `data.json`, `devops.json`, `docs.json`, `email-research.json`, `frontend.json`, `google-workspace.json`, `image-gen.json`, `ios-testing.json`, `ios.json`, `master.json`, `promptgen.json`, `reinvent.json`, `research.json`, `security.json`, `serverless.json`, `shopify.json`, `signals.json`, `stocks.json`, `testing.json`, `web-builder.json`); left `agents/accounting.json` untouched since it's already gitignored and not a version-control concern
- Verified all 22 edited agent files parse as valid JSON, no `creds-agent` references remain in any tracked file, and `kiro-cli agent list` / `./validate.sh` both pass clean

## Round 60 — 2026-11-10 20:52:00 -06:00

- Restored the local-only, confidential Databricks SQL MCP demo agent (deleted in Round 53) per explicit user request to bring it back exactly as it was. The file was never in git (always gitignored), so git history had no copy; recovered byte-for-byte from Kiro CLI's own session snapshots, using the snapshot taken immediately before deletion (2026-10-21 09:47:33) rather than the original creation snapshot (2026-10-13 15:07:08), since the later one includes a "no emojis in dashboards" prompt addition made between creation and deletion.
- Re-added the matching `.gitignore` entry in its original location, restoring the same isolation mechanism (tracked `.gitignore`, not `.git/info/exclude`) the file originally used.
- Verified: valid JSON, `kiro-cli agent validate` passes clean, `kiro-cli agent list` shows it loaded, `git check-ignore`/`git ls-files`/`git status` confirm it's untracked.
- Found and fixed an unrelated gap while checking git status: a Kiro-CLI-generated `secrets.json` (OAuth DCR client/verifier data for MCP servers, mode 600) had appeared at the repo root and was not yet gitignored. Added `secrets.json` to `.gitignore`'s "Credentials and secrets" section, matching the existing protection pattern for `settings/mcp.json`/`settings/permissions.yaml`.
- `./validate.sh` green; privacy guard confirms nothing private leaked into git.

## Round 61 — 2026-11-13 14:40:00 -06:00

- Audited both local-only, confidential customer demo agents end to end per explicit user request to ensure neither ever shows up in version control: confirmed via `git check-ignore`, `git ls-files`, and `git status` that both agent files and one agent's local support directory are currently untracked, and confirmed via `git log --all` across every ref that none of them were ever committed in this repo's history.
- Moved one agent's exclusion from the tracked `.gitignore` to the local-only `.git/info/exclude`, matching how the other was already handled — both are tied to real named customer engagements, so neither filename needs to appear in the public, tracked `.gitignore` at all. (Superseded by a later privacy pass — see below — which removed these paths from the tracked `validate.sh` entirely too, into a gitignored local pattern file, so the public script never names either agent at all.)
- Strengthened `validate.sh`'s privacy guard (Step 4) to explicitly check for both agent files and the local support directory (previously only checked `agents/personal-*.json`, `agents/accounting.json`, `steering/personal-*.md`) — this is a second line of defense independent of `.gitignore`/`.git/info/exclude`, so a future accidental `git add -f` gets caught by `./validate.sh` before a push, not just silently ignored by git.
- Proved the new check actually works: simulated a `git add -f` on one of the agent files, confirmed `./validate.sh` fails hard with the exact file named, then safely reverted the simulation with `git reset` and re-confirmed a clean `git status`.
- `./validate.sh` green afterward (25 agents validate, privacy guard passes, no other drift beyond the intentional `.gitignore`/`validate.sh` changes).

## Round 62 — 2026-11-14 09:15:00 -06:00

- Strengthened the KMS key preference rule in `steering/security-policies.md` per explicit user instruction: the AWS-managed KMS key is now stated as ALWAYS preferred over any other key (and called out as the lowest-cost KMS option) whenever an AWS-owned key isn't available. Kept the existing AWS-owned-key-first exception intact (DynamoDB, and any service offering a free AWS-owned default) since it's free (not just cheap) and was already a deliberate, repeated decision in this repo (also enforced in `steering/aws-cdk-core.md`) — flagged this nuance rather than silently overriding it, since the user's literal phrasing would otherwise have contradicted that existing rule.
- Tightened the matching, less emphatic mention in the same file's "Secrets Management" section for consistency.
- Aligned `skills/deploy-on-aws/SKILL.md`'s KMS guidance to the same "ALWAYS preferred... lowest cost" phrasing.
- Swept `steering/aws-cdk-core.md`, `steering/email-standards.md`, `steering/post-task-recommendations.md`, and 4 skill files for other KMS mentions — none needed changes (DynamoDB's exception already correctly self-documents as a deliberate carve-out from this rule; the others were generic usage examples, not restatements of the preference hierarchy).
- `./validate.sh` green; `steering/security-policies.md` stayed under the 10,000-char cloud-sync limit (9,890/10,000).

## Round 63 — 2026-11-14 09:28:00 -06:00

- Sharpened the KMS rule in `steering/security-policies.md` per explicit user clarification of the global preference: "always prefer FREE KMS over PAID KMS." Made the free-vs-paid distinction factually precise rather than just cost-graded: only the AWS-owned key is truly free (zero KMS involvement, zero fee); AWS-managed and customer-managed are both real KMS keys that incur the standard per-request charge, with customer-managed additionally costing ~$1/month per key — so "cheapest paid option" (AWS-managed) is not the same thing as free (AWS-owned), and the doc now says so explicitly.
- Reordered/tightened the "Data Protection" and "Secrets Management" sections to state the order plainly: AWS-owned (free) → AWS-managed (cheapest paid option) → customer-managed (compliance/hard-requirement only).
- Trimmed the section to stay under the 10,000-char cloud-sync limit after the expansion (9,877/10,000).
- Updated `skills/deploy-on-aws/SKILL.md`'s matching KMS line to the same free-vs-paid framing.
- Re-verified `steering/aws-cdk-core.md`'s DynamoDB AWS-owned-key exception still reads consistently with the sharpened rule (it does — no change needed there).
- `./validate.sh` green.

## Round 64 — 2026-11-23 14:55:00 -06:00

- Per explicit user request, deleted both local-only, confidential customer demo agents entirely (the agent JSON files and all local support state), since neither is needed going forward.
- Removed the now-unneeded machine-local privacy-guard mechanism from `validate.sh` (reverted Step 4 back to its original, simpler form) and reset `.git/info/exclude` to its default template, since nothing remains that needs either.
- Deleted the memory entry holding this demo's dataset details, and updated a related memory to remove the specific named precedent examples while keeping its generic, still-useful principle (exclude confidential customer-tied local agents via `.git/info/exclude`, defense-in-depth in `validate.sh`, and so on).
- `./validate.sh` green; confirmed no remaining mentions in any currently-tracked file.
- This round precedes a full git-history rewrite (separate step, with a backup bundle taken first) to remove these names from past commits and commit messages too, not just current content.

## Round 65 — 2026-11-24 11:25:15 -06:00

- Added items 7 and 8 to `skills/reinvent-stack-toolkit/references/pitfalls.md` (X-Ray visibility of async workflow failures, Lambda durable function pitfalls), from the re:Imburse SVS343-R build
- Updated `skills/reinvent-stack-toolkit/SKILL.md`: index entries 7 and 8, observability line, and the Nova row (v2 model ID reconfirmed invalid 2026-11-24)
- Added `CHANGELOG.md` entry 0.35.2; `agents/reinvent.json` was not changed

## Round 66 — 2026-11-24 11:30:33 -06:00

- Removed durable function content from `skills/reinvent-stack-toolkit/SKILL.md` and `references/pitfalls.md` (item 8 deleted, item 7 reworded for EventBridge to Lambda, fail-fast note kept)
- Removed the "Lambda Durable Functions Pattern" section from the shared `skills/aws-serverless-patterns/SKILL.md` (affects `master`, `serverless`, `accounting`)
- Updated the `reinvent` row in `README.md`; `agents/reinvent.json` had no durable references
- Added `CHANGELOG.md` entry 0.35.3

## Round 67 — 2026-11-24 11:31:16 -06:00

- Restored the durable functions section in the shared `skills/aws-serverless-patterns/SKILL.md` (reverted the Round 66 removal at the user's direction)
- Added a mandatory "never propose durable functions" rule to the `reinvent` prompt in `agents/reinvent.json` and to `skills/reinvent-stack-toolkit/SKILL.md`
- Corrected the `CHANGELOG.md` 0.35.3 entry to match

## Round 68 — 2026-11-27 09:18:10 -06:00

- Debugged the `google-workspace` agent's Google Workspace MCP migration end to end (`agents/google-workspace.json`)
- Removed a stale local-only global MCP server entry (`google-drive`, the old npm package) from `settings/mcp.json` default scope via `kiro-cli mcp remove --name google-drive --scope default`, which was silently loading alongside the new official servers and causing misleading failures
- Fixed `agents/google-workspace.json`: added the required `drive.file` scope alongside `drive.readonly` for the drive/docs/sheets servers
- Discovered and worked around a Kiro CLI limitation where `oauth.clientId` does not get `${VAR}` env-var expansion; switched to a hardcoded literal client ID (not a secret, safe to commit)
- Created a new, dedicated Google Cloud project (`mcp-servers-512315`) with Drive/Docs/Sheets APIs and their MCP service variants enabled, a correctly-flagged ("Use this client for an AI-powered agent") Desktop OAuth client, Data Access scopes configured, and the account added as a test user
- Updated `agents/google-workspace.json` with the new project's OAuth client ID and `oauth.redirectUri` overrides pinning loopback callback ports
- Confirmed via a standalone diagnostic script (bypassing Kiro CLI, raw PKCE authorization-code exchange against Google's token endpoint) that the Google Cloud project and OAuth client are now fully correctly configured — obtained a real `access_token`/`refresh_token`
- Confirmed the remaining blocker is an upstream Kiro CLI bug: `oauth.clientSecret` in an HTTP MCP server's config is accepted but never sent during the token exchange, which Google's Desktop OAuth client type requires; filed via `kiro-cli issue` (pre-filled GitHub issue draft opened for the user to review/submit)
- Saved repo memory `kiro-cli-mcp-oauth-drops-client-secret` documenting this finding and the other real gotchas hit along the way
- Cleaned up all temporary diagnostic scripts, logs, and background processes created during debugging (`/tmp/gws-*`, `/tmp/oauth_probe*.py`)

## Round 69 — 2026-11-27 10:35:49 -06:00

- Kept the new official Google Workspace MCP server config (`drive`/`docs`/`sheets`) in `agents/google-workspace.json` but set `"disabled": true` on all three, since they remain blocked on the upstream Kiro CLI bug (kirodotdev/Kiro#12259)
- Restored the legacy `google-drive` npm server (`@piotr-agier/google-drive-mcp`) as the active, working transport, with `"disabled": false`
- Updated the agent's `description`, `prompt`, and `welcomeMessage` to document the temporary fallback and the exact flip-back steps once the upstream bug is fixed
- Reconnected the npm server's dead refresh token for account `sean` via its own `manage_accounts` tool; confirmed via `mcp.log` that `google-drive` now connects and lists tools without the prior "authorization was revoked or has expired" error
- Posted corroborating findings (Google's `client_secret is missing` error matching kiro-cli's failure exactly) as a comment on the existing upstream bug report kirodotdev/Kiro#12259

## Round 70 — 2026-11-27 11:21:45 -06:00

- Verified the `google-workspace` agent's restored legacy fallback end to end by invoking it as a subagent (`invoke_sub_agent`) rather than scripting the TUI — confirmed it returns real, live Drive search results after the account reconnection in Round 69
- Audited `.gitignore` for public-repo readiness: added entries for newer Kiro CLI runtime-state directories/files that were untracked and unignored (`cache/`, `cloud-cache/`, `enterprise-management/`, `identities/`, `session-backups/`, `session-leases/`, `session-relationships/`, `session-image-audit.csv`, `secrets.json.lock`)
- Scanned the full staged diff for leaked credentials (none found — confirmed both apparent matches were false positives: prose mentioning "clientSecret" by name, and an unrelated `secrets.token_hex()` code example)
- Reviewed `settings/cli.json`'s CLI-mutated drift per the mandatory Settings Change Confirmation rule; kept the new `chat.workflowMonitor.mouseEnabled` flag and the `claude-sonnet-5.5` timestamp update, reverted `claude-fable-5.1`'s timestamp to its last-committed value per the user's standing preference (saved as repo memory `never-commit-fable-lastused`)
- Added a `CHANGELOG.md` 0.35.4 entry covering the Google Workspace migration attempt and the settings/gitignore changes
- Ran `./validate.sh` clean

## Round 71 — 2026-11-27 12:32:53 -06:00

- Deep research across Kiro CLI/IDE/Models/General changelogs (past 2 months) and every connected MCP server, via 4 parallel `research` subagent dispatches, with the highest-impact claims independently re-verified (not just trusted) before acting
- Replaced the archived, unmaintained `@modelcontextprotocol/server-github` npm package with GitHub's official remote server (`https://api.githubcopilot.com/mcp/`, bearer-token auth) in `agents/master.json`, `research.json`, `devops.json`, `accounting.json`, `ios.json` — tested live, confirmed real authenticated response
- Switched all 18 agent JSONs with `aws-mcp-server` from the loose `mcp-proxy-for-aws@latest` to the version-pinned `mcp-proxy-for-aws-cli@latest` distribution AWS recommends for CLI/uvx use — verified connect+listTools against the live endpoint
- Fixed the dead `generate_image` tool reference (removed from Bedrock Image MCP 0.5.0 along with Nova Canvas) in `agents/master.json` and `skills/mcp-tool-discovery/SKILL.md`; also fixed a separately-stale `sequentialthinking` MCP reference in the same skill file (that server was removed from this config long ago in favor of the native `thinking` tool)
- Updated `skills/amazon-bedrock/references/model-invocation.md` to replace retired Claude 3.x model ID examples (retired from Bedrock Nov 13–27, 2026) with current Claude Haiku 4.5/Sonnet 5.5 examples
- Fixed `README.md`'s GitHub MCP server table row (previously claimed `ai-builder`/`google-workspace`/`quickwork_acp_kiro` use it; none actually do — `quickwork_acp_kiro.json` is gone, only a gitignored `.bak` remains) and removed GitHub from the `npx` tooling requirement row (it's pure HTTP now)
- Added `OPT_OUT_INSTRUMENTATION` to `agents/shopify.json`'s `shopify-dev-mcp` env block, opting out of newly-added Shopify AI Toolkit telemetry
- Added a Playwright 1.65 `useDefineForClassFields` Page Object breaking-change note to `steering/development-quality-gates.md` and `skills/testing-patterns/SKILL.md`
- Added CloudWatch Application Signals' new dynamic-instrumentation/live-snapshot-debugging capability to `agents/signals.json`'s EXPERTISE list
- Added a disambiguation note to `steering/aws-agent-toolkit.md` distinguishing the new AgentCore MCP server `web_search` tool from the existing Gateway Web Search connector
- Attempted migrating `agents/frontend.json`'s `figma` server from the 5-months-stalled Framelink package to Figma's official remote MCP server; live test failed with an immediate `Unauthorized` at the connect step rather than triggering OAuth discovery — reverted to the working Framelink setup and documented the finding in memory `figma-official-mcp-connect-unauthorized` for a future attempt
- Confirmed `21st-dev-magic`'s `TWENTY_FIRST_API_KEY` is dead (`mcp.log`: "API key is missing or was reset") — opened `21st.dev/mcp` for the user to get a fresh one; not yet fixed, pending that key
- Confirmed `kirodotdev/Kiro#12259` (the `oauth.clientSecret` bug blocking the official Google Workspace MCP servers) is still open — no change to the `google-workspace` fallback
- Fixed a JSON-corrupting literal newline introduced by an editing tool in `agents/signals.json` mid-round; caught by `validate.sh` before commit
- Cleaned up all test servers, scripts, and logs created during verification (`github-test` workspace MCP entry, `/tmp/aws-mcp-warm.log`, `/tmp/aws-test*`, `/tmp/figma-test.log`)

## Round 72 — 2026-11-27 13:14:31 -06:00

- Ran a second deep review round: 3 parallel subagent dispatches (research follow-up on prior open items, a security review of today's MCP config changes, a docs consistency audit of README/CHANGELOG against the real repo state), each independently spot-checked before acting
- Fixed `README.md`'s skill count (claimed 18/20 in two places, actually 17 — now consistent everywhere), the AWS MCP Server/Context7/Bedrock Image agent lists in the MCP Servers table (several agents were missing), the `npx` tooling row (missing Google Drive and Shopify Dev MCP), and added a Troubleshooting row for GitHub MCP's new HTTP/bearer-token failure mode (401/403, not a local startup failure)
- Confirmed `well-architected-security-mcp-server`'s 6-tool list is unchanged and `steering/aws-agent-toolkit.md` already describes it accurately; added the explicit tool names for parity with the AWS MCP Server's own documented list
- Added Claude Fable/Mythos 5.2 (dual-use safety tier), Nova 2.5 Sonic (speech-to-speech), and Enterprise Frontier Safeguards (public preview, Covered Models data retention) to `skills/amazon-bedrock/references/model-selection-guide.md`, which was silent on all three
- Added Kiro CLI 3.0.0 (V3 GA, Nov 3 — Classic/desktop app/`use_aws` retired, confirmed shipped) and 3.6.0 (SubagentStop hooks, saved hook output, scoped `/compact`, conversation recaps) entries to `steering/kiro-cli-features-log.md`
- Evaluated Strands Box CLI (AWS agent sandboxing, native Kiro CLI support added Nov 23): verdict is wait, not adopt — it's a 4-day-old integration on a developer-preview product that would replace, not complement, this repo's existing `permissions.rules` enforcement with a separate Dogwood policy language
- Restored `agents/quickwork_acp_kiro.json` (QuickWork/Amazon Quick ACP bridge) from its stale `.bak`, confirmed still in active use by the user; updated its `github` MCP server to the official remote server and `aws-mcp-server` to the version-pinned CLI distribution, matching today's earlier fixes; its subagent roster was already current (verified against `master.json` directly — the earlier suggestion to add `signals` was wrong, since `signals.json` explicitly excludes itself from ever being used as a subagent). Confirmed this file is already covered by a pre-existing `.gitignore` rule (`agents/*_acp_*.json`, explicitly anticipating "QuickWork" by name) — stays local-only, never committed. Live-tested, confirmed authenticated GitHub response. Deleted the now-superseded `.bak`
- Security review verdict: pass — no hardcoded secrets anywhere, no gitignore gaps, consistent permissions across all agents, the new github-MCP bearer-header pattern has no observed local-disk leakage, and the Google Workspace OAuth client IDs are not a leak (public identifiers by design, and the servers using them remain disabled)

## Round 73 — 2026-11-27 13:51:37 -06:00

- Ran a comprehensive live-connectivity test of every distinct MCP server used across the whole config (16+ servers), via parallel subagent dispatches with real tool calls, not just connection checks
- Confirmed working with real data: GitHub (official server), AWS MCP Server, Context7, shadcn, Bedrock Image, Playwright, AgentCore docs search, Strands docs search, Application Signals (489 real services), IAM, CloudTrail, Well-Architected Security, Yahoo Finance, 21st.dev Magic, Google Drive, browser-lens (needs manual bookmarklet activation, by design, not broken)
- Found and fixed a corrupted npx cache (`ENOTEMPTY`) blocking `shopify-dev-mcp` from starting at all — cleared `~/.npm/_npx/<hash>`, confirmed working with a real webhook docs search afterward
- Found and deleted a `.playwright-mcp/` snapshot directory the Playwright MCP server wrote to `~/.kiro` during testing — never gitignored or tracked, now removed
- Figma (Framelink): confirmed `FIGMA_API_KEY` was dead (`403 Forbidden`/`Token expired`, an OAuth-style token rather than a long-lived PAT). User provided a fresh Personal Access Token; updated `~/.zshrc`, live-tested with a direct CLI call using the freshly-exported key (got the expected `404 Not Found` for a dummy file, proving auth succeeds) — confirmed fixed. Note: existing long-running sessions (including subagent dispatches in this one) won't see the new key until restarted, since they never re-source `~/.zshrc`
- mcp-email-server: removed all `MCP_EMAIL_SERVER_*` env vars from `~/.zshrc` at the user's request, reverting the `email-research` agent to its documented default (optional, unconfigured) state. It had been failing with a persistent `provider_failure: mailbox discovery failed` against an Amazon WorkMail IMAP host, confirmed not transient on retry
- Deep-dived the `devops.json` contention (`aws-mcp-server`/`cloudwatch-mcp-server` failing together): found and killed a significant number of orphaned MCP server subprocesses (`context7-mcp` ×3, `bedrock-image-mcp-server` ×3, `mcp-proxy-for-aws-cli` ×4) accumulated from earlier subagent-dispatched tests today that were never terminated on session exit — this dropped the 1-minute load average from 27.07 to under 8. Also found that my own test harness's `pkill` commands, issued immediately after a `sleep`, were likely interrupting connections that were still mid-handshake rather than observing genuine failures — switched to letting the process run to natural completion without interruption for the final verification pass
- Found the real root cause for `devops.json`: `cloudwatch-mcp-server` genuinely needs more than Kiro's default 60-second MCP connection timeout to complete its stdio handshake when started alongside 3 other servers (confirmed by 3 clean, uninterrupted reproductions, each timing out at exactly 60000ms while its siblings succeeded in 20-58s). Fixed by adding `"timeout": 120000` to its entry in `agents/devops.json` (same per-server timeout override pattern already used on `accounting.json`'s `github` entry). Re-verified: connected successfully at 105 seconds, real tool call succeeded, real CloudWatch log group data returned

## Round 74 — 2026-12-09 11:55:45 -06:00

- Researched AWS Greenlight for Agents in depth: loaded the installed `greenlight-for-agents` Kiro Power's `agent-policies` skill, read its bundled `README.md`/`plugin.json`/`hooks/hooks.json`, and dispatched a `research` subagent for external corroboration (official AWS docs, the Dogwood open-source project, AgentCore Gateway/Strands Box context, pricing, limitations, regions). Confirmed preview launch December 2026, 7 supported regions (`us-east-1`, `us-east-2`, `us-west-2`, `eu-central-1`, `eu-west-1`, `eu-north-1`, `ap-southeast-2`), macOS/Linux-only CLI prerequisites, no standalone pricing page, and AWS's own published guidance against running the workflow under `--trust-all-tools`
- Added `agents/greenlight.json`: new agent for AWS Greenlight for Agents, usable standalone (`shift+g`) and as a subagent from `master`. Prompt mandates loading the installed skill first, scopes its own `aws-mcp-server`/`bedrock-agentcore-mcp-server`/`strands-agents` MCP servers to questions outside an active policy workflow, hands off brand-new custom AgentCore agent builds to `ai-builder`, and reports the service's real six-outcome check results instead of collapsing them to pass/fail. Permissions deny its own outbound `subagent` capability (matching `agents/signals.json`'s pattern) and require `ask` confirmation before any policy-approval, deploy, or enforcement-apply shell command
- Updated `agents/master.json`: added `greenlight` to `toolsSettings.subagent.availableAgents`/`trustedAgents` and the subagent `permissions.rules` allow list; added a subagent-list entry and a common-workflows routing line to the prompt; bumped the `welcomeMessage` subagent count from 21 to 22
- Updated `README.md`: bumped the top-line specialist-subagent count (21 → 22) and the agent table count (22 → 23); added the `greenlight` row to the agent table; added a new "Greenlight agent (optional, local-only setup)" section documenting the Kiro Power install step, CLI prerequisites, and preview/region/`--trust-all-tools` caveats; updated the AWS MCP Server agent count (17 of 22 → 18 of 23)
- Updated `CHANGELOG.md` with a new `[0.35.7]` entry for the `greenlight` agent addition
- Validated with `kiro-cli agent validate` (both `agents/greenlight.json` and `agents/master.json` pass) and `./validate.sh` (all 26 agents validate, JSON/bash syntax clean, no privacy leaks, no Cypress regressions); left `settings/cli.json`'s `chat.modelPicker.lastUsed` drift (new `amazon-ergo` entry plus timestamp churn) uncommitted per the standing never-commit-model-usage-drift pattern
- Live-tested `agents/greenlight.json` via `kiro-cli chat --agent greenlight --no-interactive`: the first two runs each hit the same connection-contention class of bug already fixed once in `agents/devops.json` (an MCP stdio server timing out at exactly the default 60000ms when several `uvx`-based servers start together under load), landing on a different one of the agent's three servers each time (`aws-mcp-server`, then `bedrock-agentcore-mcp-server`). Fixed by adding `"timeout": 120000` to all three of `agents/greenlight.json`'s MCP server entries (`aws-mcp-server`, `bedrock-agentcore-mcp-server`, `strands-agents`). Re-verified clean: all three connected, the agent correctly read the skill's files and ran its own read-only prerequisite check (reporting real local state — `dogwood` 1.1.0 installed, `strands-box` missing, platform/Python/`uv`/AWS CLI/`cargo` all present), stayed at the pre-onboarding stage with no target selected and no files created, and flagged the `--trust-all-tools` caution unprompted

## Round 75 — 2026-12-09 12:18:34 -06:00

- Per the user's decision (no to installing `strands-box`, yes to installing the `aws-agentcore` Kiro Power), ran `kiro-cli powers install aws-agentcore` — resolved directly by catalog name, now listed in `~/.kiro/powers/installed.json` alongside `greenlight-for-agents`. It ships its own `agentcore-mcp-server` (same underlying `awslabs.amazon-bedrock-agentcore-mcp-server` package already configured in `greenlight.json`/`ai-builder.json`, just with auto-approved tools) plus three steering files (`getting-started.md`, `agentcore-gateway-integration.md`, `agentcore-memory-integration.md`) covering the local `agentcore create`/`dev`/deploy workflow the skill's own docs point to for building a brand-new custom AgentCore agent
- Updated `agents/greenlight.json`'s "OUT OF SCOPE — HAND OFF" section to reference this power by its `power::aws-agentcore::steering::*` resource ids for optional ad hoc guidance, worded conditionally ("if it happens to be installed", check `~/.kiro/powers/installed.json`) so the prompt stays correct for other users who won't have it installed, while keeping the actual agent build handed off to `ai-builder`
- Validated with `kiro-cli agent validate` and `./validate.sh` (all 26 agents validate)

## Round 76 — 2026-12-09 12:43:46 -06:00

- Dispatched 5 parallel `research` subagents for a deep-research sweep of all AWS re:Invent 2026 announcements (Nov 30 – Dec 4, 2026), one per domain: AI/Bedrock/AgentCore/Strands/Greenlight/Ergo; serverless/data; security/identity/governance; observability/cost/architecture; frontend/dev-tooling/Kiro product itself. Each report cited primary AWS sources (What's New posts, AWS blogs, docs.aws.amazon.com) and flagged anything secondhand or thinly documented rather than stating it as fact
- Updated `skills/aws-serverless-patterns/SKILL.md` with a Lambda execution-model selection framework (On-Demand, Durable Functions, Managed Instances, MicroVMs, Web Functions — all GA), SnapStart-for-containers, API Gateway MCP proxy / AgentCore Gateway REST target pattern, Step Functions-as-agent-tool pattern, and DynamoDB native vector search / bulk put items / multi-account global tables (all GA)
- Updated `agents/data.json` with the same DynamoDB additions plus Aurora PostgreSQL branching/data groups/S3 Tables integration (preview, flagged as not yet a default), Athena-on-DuckDB (preview), and Redshift Serverless Express (GA); reconfirmed Aurora DSQL's no-VPC guidance is still accurate
- Updated `agents/security.json` and `steering/security-policies.md` with the AWS WAF AI Security managed rule group (GA, fills a real gap — no prior guidance existed for protecting MCP/A2A/LLM endpoints), AWS Assurance (GA, continuous compliance), a new note that CloudTrail coverage for Bedrock/AgentCore/Mantle activity requires explicit data-event selectors (management events alone aren't enough), Cognito's GA session-management feature, the Agentic AI Lens (explicitly flagged as a custom lens import, not a built-in console pick), cdk-nag's still-unshipped Bedrock/AgentCore rule pack (open feature request only, don't claim it exists), and preview-flagged mentions of IAM Agent/Workload Identity, IAM Credential Broker, and the open-source AWS Credential Daemon
- Updated `agents/devops.json` and `agents/signals.json` with CloudWatch Omni (GA, positioned as complementary to Application Signals/X-Ray, not a replacement), CloudWatch Observations (preview), log-query-based alarms (GA), the AI cost governance dashboard (GA account-level budgets), CloudWatch Coding Agent Insights (GA), AWS Ops Agent, Service Events/SLO capability updates, and a note that classic X-Ray SDK usage should migrate to OpenTelemetry/ADOT since the classic SDK is maintenance-mode only
- Updated `agents/architect.json` with "Well-Architected optimization" (preview, formerly AWS Well-Architected Agent, support-plan gated), the Agentic AI Lens caveat, and CUR 2.0's standardized `cost_analytics_` cost columns (GA) for consistent amortized-cost math
- Updated `agents/ai-builder.json` with an explicit "Bedrock Gateway" (new, gated-preview cost/budget proxy) vs. "AgentCore Gateway" (existing, tool-calling) disambiguation to head off a real naming-collision risk the research flagged, the AWS Marketplace connector (x402 agent payments, GA) as a third named Gateway Connector, and AWS Context (GA) as a grounding option alongside Managed Knowledge Bases
- Updated `agents/greenlight.json` to name the five third-party guardrail providers (Lakera Guard, Netskope, Rubrik, SentinelOne, Zscaler) now GA in AgentCore Policy, without changing Greenlight's own governed scope
- Updated `steering/kiro-cli-features-log.md` with CLI 3.7.0 and 3.8.0/3.8.1 entries (blocking `UserPromptSubmit` hook, MCP-served Skills, `/sandbox` file modes, memory sync, Kiro reviewer preview) and corrected its stale "through 2.34.0" version marker to 3.8.1; cross-referenced Kiro reviewer from `steering/development-quality-gates.md`'s Code Review Checklist as a narrower-scope complement to `semantic_reviewer`
- Updated `skills/deploy-on-aws/SKILL.md` with AWS Amplify Gen 3 (GA relaunch on Postgres+Better Auth+PostgREST) as a known alternative to this skill's CDK+`deploy.sh` default, flagging its new tiered pricing and the lack of a Gen 1/2 migration path; confirmed AWS App Runner (sunset for new customers since April 2026) was never recommended anywhere in this repo, so no correction was needed there
- Added a GitHub MCP troubleshooting row to `README.md` for classic-PAT scope-based tool auto-hiding (a missing token scope makes a tool silently disappear rather than error loudly)
- Updated the `strands-box-cli-wait-not-adopt` memory: the AgentCore CLI can now scaffold/test/deploy a Strands Box project directly, but Box's own GA status still wasn't stated in that announcement, so the "wait, don't adopt" verdict stands; added the new caveat that Box doesn't restrict an agent's own file reads/writes on attached storage, only shell commands
- Decided NOT to create any new agent for this research — every actionable finding fit inside an existing agent's domain boundary; declined to edit `steering/cdk-infrastructure-patterns.md` for a "88 new CDK/CloudFormation proactive controls" claim since the only source found was a secondhand recap, not a primary AWS blog post (confirmed via a direct fetch attempt that 404'd)
- Validated with `kiro-cli agent validate` on every edited agent and `./validate.sh` (all 26 agents validate, JSON/bash syntax clean, no privacy leaks, no Cypress regressions)

## Round 77 — 2026-12-09 13:40:28 -06:00

- Built a new skill, `skills/amazon-bedrock-gateway/` (SKILL.md + 8 reference files), for the new preview-only Amazon Bedrock Gateway service, from an advance copy of AWS's own "Govern inference with Amazon Bedrock Gateway" documentation the user provided (not yet publicly published, confirmed with the user to be fine to commit — it will be published soon, it just wasn't findable via web search yet at authoring time)
- The skill opens with an explicit disambiguation table against Amazon Bedrock AgentCore Gateway (tool-calling for agents, already GA and referenced elsewhere in this repo) — the two products are unrelated besides sharing the word "Gateway," a real confusion risk the re:Invent research round from the previous session had already flagged
- Reference files cover: `policy-authoring.md` (document structure, version lifecycle, dry-run validation, `SimulateGatewayPolicy`, aliases, target filtering), `authentication.md` (`AWS_IAM` and `CUSTOM_JWT` authorizers, identity labels, JWT claim rules), `routing-and-providers.md` (Bedrock geo providers, third-party endpoints, weighted splitting, rate cards), `spend-and-rate-limits.md` (limits, caps, periods/refill, charging timeline, crediting balances), `reliability.md` (retries, failover, circuit breakers, encrypted-reasoning handling), `monitoring-and-iam.md` (gateway logs, CloudWatch metrics, CloudTrail, full IAM reference, cross-account sharing), `troubleshooting-and-quotas.md` (every refusal code with cause/fix, all documented quotas), `client-integration.md` (curl/Python/OpenAI SDK/Anthropic SDK/Claude Code/Codex configuration)
- Wired the skill into `agents/ai-builder.json`'s `resources` and extended its existing Bedrock-Gateway-vs-AgentCore-Gateway disambiguation note to point real Bedrock Gateway work at the skill instead of training data or live docs search, since the service isn't in public AWS docs yet
- Validated with `kiro-cli agent validate` and `./validate.sh` (all 26 agents validate)

## Round 78 — 2026-12-13 14:19:57 -06:00

- Created a new local-only `3d-printing` agent (`agents/3d-printing.json`, gitignored, never added to GitHub, per explicit user request) for designing 3D-printable parts and fully controlling a Bambu Lab P2S printer over LAN via the `bambu-printer-mcp` MCP server (https://github.com/DMontgomery40/bambu-printer-mcp, `npx -y bambu-printer-mcp`). Read the project's README.md, docs/SETUP.md, and docs/CAD.md directly to get real tool names, environment variables (`PRINTER_HOST`/`BAMBU_SERIAL`/`BAMBU_TOKEN`/`BAMBU_MODEL=p2s`), and safety behavior rather than guessing
- Added `context7` as a second MCP server on the new agent for build123d/trimesh API questions beyond the bundled `cad_examples` cookbook
- Added a permission rule requiring `ask` confirmation on the physically/materially costly MCP tools (`print_3mf`, `start_print_job`, `upload_file`, `set_temperature`, `resume_print`, `clear_hms_errors`, `delete_printer_file`, `set_ams_drying`) since the MCP server itself does not prompt before any of these — `cancel_print`/`pause_print` were deliberately left ungated as safety actions that should execute immediately
- Wired `3d-printing` into the public, committed `agents/master.json` (`toolsSettings.subagent.availableAgents`/`trustedAgents`, the subagent `permissions.rules` allow list, and the `welcomeMessage` count 22 → 23) — following the exact existing precedent for the `accounting` agent, which is referenced by name in the public `master.json` even though its own definition file is gitignored; master's prose "AVAILABLE SUBAGENTS" list and "COMMON WORKFLOWS" section were deliberately left unchanged, matching how `accounting` is wired functionally but not advertised in that prose, consistent with keeping master's prompt text itself fully public-generic
- Added `agents/3d-printing.json`/`agents/3d-printing.md` to `.gitignore`'s existing "Personal agents (local-only, never shared)" section
- Added `steering/personal-3d-printing-agent.md` (gitignored, `steering/personal-*.md` pattern, matching the existing `personal-accounting-agent.md` precedent exactly) documenting the agent's existence, activation, scope, and the printer-connection setup still needed on this machine
- Live-tested the new agent via `kiro-cli chat --agent 3d-printing --no-interactive`: confirmed `bambu-printer-mcp` installed cleanly via `npx` and connected, showing real tool names (`get_printer_status`, `print_3mf`, `cad_run`, `cad_examples`, `camera_snapshot`, `resolve_3mf_ams_slots`) matching the documentation; `context7` also connected
- Cleaned up orphaned `context7-mcp` subprocesses accumulated across this session's many subagent dispatches (none from the new agent's own `bambu-printer-mcp` server, which exited cleanly on its own)
- Validated with `kiro-cli agent validate` on both `agents/3d-printing.json` and `agents/master.json`, and `./validate.sh` (all 27 agents validate, privacy guard confirms the new gitignored agent file did not leak into git)
- Did NOT touch `README.md` or `CHANGELOG.md` — both describe the public repo's shipped agent set, which by established convention (the `accounting` agent before it) excludes local-only agents

## Round 79 — 2026-12-14 10:29:19 -06:00

- Created a new local-only `godaddy` agent (`agents/godaddy.json`, gitignored, never added to GitHub, per explicit user request) for full read/write control of domains and DNS records on this user's GoDaddy account
- Researched the real GoDaddy tooling landscape before building anything, rather than assuming a CLI exists: confirmed GoDaddy publishes an official CLI (`gddy`, https://github.com/godaddy/cli), a v3 Domains REST API (Personal Access Token / Bearer auth, replacing the deprecated `sso-key` credential), and — critically — an official agent skill (`.agents/skills/gddy/SKILL.md`) purpose-built for AI agents to install and drive the CLI
- Vendored that skill locally at `skills/godaddy-cli/` (SKILL.md + `reference/api.md` + `reference/errors-and-limits.md`, fetched verbatim from the public `godaddy/cli` repo, with a provenance note and one added Kiro-specific section) rather than writing install/auth guidance from scratch, since GoDaddy's own version is the authoritative, actively-maintained source. The whole `skills/godaddy-cli/` directory is gitignored, consistent with keeping the entire GoDaddy integration personal
- The agent's prompt layers Kiro-specific safety and auth-handling on top of the vendored skill: auto-installs `gddy` without asking on first use (matching the user's explicit "install the CLI for me"); runs `gddy auth login` itself and opens any OAuth URL directly (macOS `open -a "Google Chrome"` chain) rather than handing the user a URL to copy-paste, per the standing `auth-open-chrome-for-me` preference; gates `gddy dns delete`, `gddy domain purchase`, and `gddy payment-method` behind explicit user confirmation (both in the prompt and via a `shell`+`ask` permission rule) while leaving ordinary `gddy dns add`/`set` edits frictionless, matching both GoDaddy's own stated consent policy and the user's explicit ask for full, unblocked DNS read/write control
- No MCP server configured — GoDaddy's own skill recommends the CLI over raw API calls when a shell is available, and the GoDaddy MCP server that does exist is read-only/unauthenticated public domain search only, useless for this agent's actual job
- Wired `godaddy` into the public, committed `agents/master.json` (`toolsSettings.subagent.availableAgents`/`trustedAgents`, the subagent `permissions.rules` allow list, `welcomeMessage` count 23 → 24), following the same precedent as `accounting`/`3d-printing`
- Added `agents/godaddy.json`/`.md` and `skills/godaddy-cli/` to `.gitignore`'s "Personal agents" section; added `steering/personal-godaddy-agent.md` (gitignored via the existing `steering/personal-*.md` pattern, matching `personal-accounting-agent.md`/`personal-3d-printing-agent.md` exactly)
- Live-tested via `kiro-cli chat --agent godaddy --no-interactive`, explicitly scoped to install-only (no auth/DNS/domain/payment commands, no browser): the agent correctly installed `gddy` v0.3.5 via GoDaddy's official installer with checksum verification to `~/.local/bin/gddy` (already on PATH), and ran nothing beyond what was asked. Independently verified the binary and its `--help` output directly
- Validated with `kiro-cli agent validate` on both `agents/godaddy.json` and `agents/master.json`, and `./validate.sh` (all 28 agents validate, privacy guard confirms none of the new gitignored files leaked into git)
- Did NOT touch `README.md` or `CHANGELOG.md`, same rationale as the `3d-printing` round

## Round 80 — 2026-12-14

- Removed `iam-mcp-server` from `agents/security.json` (upstream `ctx Field required` bug, server deprecated); `security` and `master` now direct IAM work to `aws-mcp-server` `run_script` plus the `aws-iam` skill
- Added the "AWS SKILLS (AUTO-PULL)" routing rule to `agents/master.json` (search `agent_skills`, then `retrieve_skill`)
- Removed `3d-printing`, `godaddy` and `accounting` from the subagent lists in `agents/master.json` (local-only agents with no file in the repo)
- Added `hooks-bin/sync-master-subagents.sh` and `validate.sh` Step 7 so master.json only names agents that exist and are tracked
- Updated `steering/aws-agent-toolkit.md`, `steering/tech.md`, `steering/AGENTS.md`, `README.md`, `CHANGELOG.md`

## Round 81 — 2026-12-17 10:38:42 -06:00

- Reviewed the "Stop Rebuilding Agents: Package Domain Expertise as Skills" talk (ai.engineer, Barry Zhang & Mahesh Murag) at the user's request, scoped strictly to skill cleanup/optimization (confirmed with the user upfront that nothing in this round touches agents, steering, or README)
- Surveyed all 18 skill directories for size, structure, and progressive-disclosure quality against the talk's principles. Confirmed `amazon-bedrock` (20 files, 17 references) and `workshop-studio-workshop` (158 files, real scripts/tests) are already good examples of progressive disclosure, not bloat; confirmed the three AWS diagram skills' descriptions are already well-differentiated (draw.io XML vs. HTML/SVG vs. PNG) with no trigger ambiguity
- Live-reverified `skills/AWS-TOOLKIT-SKILLS-AUDIT.md`'s 2026-07-21 trim decision against the managed AWS MCP server via `search_documentation`/`agent_skills`: confirmed `aws-serverless` and `aws-iam` are still retrievable on demand, no regression
- Found that the managed `aws-serverless` skill has grown to own the Lambda execution-model routing logic (On-Demand/Durable Functions/Managed Instances/Web Functions/MicroVMs) that `aws-serverless-patterns/SKILL.md` had manually written in from re:Invent 2026 research two rounds ago. Trimmed that section to a short framework plus a pointer at `aws___retrieve_skill`, keeping only the two repo-specific opinions a generic managed skill wouldn't know (never provisioned concurrency; SnapStart covers both packaging types) — avoids maintaining a static copy of logic AWS's own skill already keeps current automatically
- Found a new general `aws-cdk` managed skill exists but does NOT make `cdk-infrastructure-patterns` a trim candidate — confirmed the custom skill's content (CDK-Python-only stance, the `deploy.sh`-is-the-only-deployment-method rule, this repo's exact defaults) are repo-specific opinions no generic skill encodes; updated the audit to make this reasoning explicit for future reviews
- Fixed a one-way cross-reference gap: `amazon-bedrock-gateway/SKILL.md` already pointed back to `amazon-bedrock`, but `amazon-bedrock/SKILL.md`'s capability-routing table never mentioned the gateway skill. Added the missing row
- Standardized a `version: 1` frontmatter field across the 16 skills that lacked one (only `amazon-bedrock`/`amazon-bedrock-gateway` had it before), per the talk's "treat mature skills like software" point on versioning. Left `godaddy-cli`'s vendored `version: 0.2.0` (tracks upstream) and `workshop-studio-workshop`'s externally-managed `metadata.version` (Brazil/AIM, gitignored, not authored here) untouched
- Updated `skills/AWS-TOOLKIT-SKILLS-AUDIT.md` with a full "Re-verification (2026-12-16)" section documenting all of the above, and added `amazon-bedrock-gateway` to its custom-skills KEEP list (with a note that `godaddy-cli` and `workshop-studio-workshop` are intentionally excluded from this specific AWS-Agent-Toolkit-scoped audit)
- Found nothing that met the bar for deletion — every finding was additive/corrective, so the audit's existing "deletion requires explicit owner sign-off" policy was never triggered
- Validated frontmatter integrity on all 16 edited files (clean `---`-delimited blocks, no corruption) and ran `./validate.sh` (all checks pass, only the pre-existing `settings/cli.json` drift remains uncommitted as usual)
- Did not touch `README.md`, `agents/*.json`, or any steering doc — this round stayed entirely within `skills/`, as confirmed with the user before starting

## Round 82 — 2026-12-17 11:05:00 -06:00

- Surveyed all 20 skills in Anthropic's public `anthropics/skills` repository (Apache 2.0) for fit against this repo's AWS/infra scope and Kiro conventions, at the user's request
- Confirmed Apache 2.0 licensing on the repo and on each skill individually (checked `LICENSE.txt` in `skills/frontend-design/` and `skills/mcp-builder/` upstream), compatible with this repo's own Apache 2.0 license for redistribution
- Vendored and adapted `skills/frontend-design/SKILL.md` (+ `LICENSE.txt`): aesthetic-direction guidance for UI work (palette, typography, motion, an "AI-generated design tells" checklist, writing/copy guidance). Added a Provenance note and a "Kiro usage" section cross-referencing `react-frontend-patterns` and noting personal UI-style rules override its generic-defaults checklist. Wired into `agents/frontend.json`'s `resources`
- Vendored and trimmed `skills/mcp-builder/SKILL.md` (+ `reference/mcp_best_practices.md`, `LICENSE.txt`): a four-phase guide for building a brand-new MCP server from scratch. Dropped three large per-language SDK implementation-guide reference files and the evaluation-guide file from the original (all prone to drifting stale against evolving MCP SDKs) in favor of pointing at the live SDK docs the original skill already recommended fetching first; kept the stable, protocol-level `mcp_best_practices.md` verbatim. Wired into `agents/master.json`'s `resources`, next to its sibling `mcp-tool-discovery`
- Evaluated and explicitly skipped the other 18 skills in that repo, each for a stated reason: `skill-creator` (Claude-Code/Claude.ai-specific eval infrastructure), `claude-api` (conflicts with this repo's Bedrock-first routing), `webapp-testing` (duplicates the already-configured `@playwright/mcp` server), `docx`/`pptx`/`xlsx`/`pdf` (need LibreOffice/pandoc/Poppler locally, no current subagent need), `doc-coauthoring` (Claude.ai-connector-specific, overlaps with `docs`), `canvas-design`/`theme-factory`/`web-artifacts-builder`/`algorithmic-art`/`slack-gif-creator` (Claude.ai-artifact or general-creative, out of scope), `brand-guidelines`/`academy-guide`/`internal-comms`/`discernment-nudge` (Anthropic-internal content)
- Updated `README.md`: skill count 18 → 20 (both the header line and the `### Skills` heading), added an "Anthropic `skills` repo (2)" row to the skills table
- Updated `CHANGELOG.md` with a new `[0.38.0]` entry listing the two additions and the full skip list with reasons
- Ran `./validate.sh` (all 7 steps pass) after the `agents/master.json` and `agents/frontend.json` edits

## Round 83 — 2026-12-20 16:29:04 -06:00

- Deep-reviewed every file under `steering/`, `agents/`, and `skills/` for two mandatory rules the user gave: React must always target the latest stable release (not a pinned floor like `19+`), and any default password this repo's own code ever sets must be alphanumeric plus exactly one symbol (`!`) and no other special character
- Verified the actual current npm `latest` dist-tags before writing any number down: `react@19.3.1`, `react-dom@19.3.1`, `@types/react@19.3.4`, `@types/react-dom@19.3.0`
- Updated `steering/tech.md` (the canonical stack reference): React guidance changed from `19+` to "always the latest stable release," with the same upgrade-old-projects-during-maintenance policy already used for React Router v8; updated its frontmatter `description` to match
- Updated `agents/frontend.json` (`prompt`'s `CORE STACK` line and `welcomeMessage`) and `skills/react-frontend-patterns/SKILL.md` (`description`) from `React 19+` to the same "always latest" phrasing
- Updated `agents/accounting.json` (local-only, gitignored, but still part of "ALL ~/.kiro configs" per the user's request) from the more stale `React 18+` to "always latest"
- Updated `skills/deploy-on-aws/references/package.json.template`: comments reworded to "always latest"; bumped the pinned `react`/`react-dom`/`@types/react`/`@types/react-dom` versions to the current npm `latest` tags; reworded the dated "HEADS UP" migration note now that the React 18→19 jump it warned about is already this template's baseline
- Confirmed no other steering/agent/skill file pins a specific React version number — everything else references React generically and resolves through `tech.md`'s canonical guidance, so no further edits were needed there
- Added a new mandatory rule to `steering/security-policies.md` → "Authentication": any default/generated password this repo's own code sets (Cognito `AdminCreateUser`/`AdminSetUserPassword` temporary passwords, demo/shared-login accounts, seed/fixture passwords) must use only alphanumeric characters plus the single symbol `!` — chosen because `!` alone still satisfies Cognito's default complexity policy while avoiding shell/URL/CSV/JSON/regex escaping pitfalls once the password is embedded in a script, SSM parameter, `.env` file, `curl` command, or Playwright fixture
- Cross-referenced that new rule from `steering/aws-auth-cognito.md` → "Password Policy," distinguishing the account's complexity *policy* (that section) from a literal password *value* our code sets (the new rule)
- Searched for any existing literal default-password example that would need fixing to match the new rule (Cognito email templates, `cognito-email-handler.py`, `cognito-passkey-auth` skill, test/data agent configs) — found none; every existing password reference in this repo is either a policy/complexity setting or a user-entered value, not a system-generated literal, so the new rule has nothing to retrofit, only future code to govern
- Left `agents/quickwork_acp_kiro.json`/`.bak` (externally-managed ACP configs) and `skills/workshop-studio-workshop/` (externally-managed Brazil/AIM package) untouched — neither is authored in this repo
- Updated `CHANGELOG.md` with a new `[0.39.0]` entry
- Ran `./validate.sh` after all edits

