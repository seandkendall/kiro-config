# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.39.0] - React: always latest; mandatory default-password character set

### Changed

- `steering/tech.md`: React guidance changed from a pinned floor (`19+`) to "always the latest
  stable release" (19.3.1 as of writing), with the same upgrade-old-projects-during-maintenance
  policy this file already uses for React Router v8. Updated the frontmatter `description` to
  match
- `agents/frontend.json`: `prompt`'s `CORE STACK` line and `welcomeMessage` updated to the same
  "always latest" phrasing instead of `React 19+`
- `agents/accounting.json` (local-only): `React 18+` → "always latest" — this one was stale even
  under the old floor-based wording
- `skills/react-frontend-patterns/SKILL.md`: `description` frontmatter updated to "always latest"
- `skills/deploy-on-aws/references/package.json.template`: comments updated to "always latest";
  bumped the pinned `react`/`react-dom` to `^19.3.1` and `@types/react`/`@types/react-dom` to
  `^19.3.4`/`^19.3.0` (current npm `latest` dist-tags as of this change); reworded the "HEADS UP"
  migration note now that the React 18→19 jump it referenced is already the template's baseline

### Added

- `steering/security-policies.md` → "Authentication": new mandatory rule — whenever this
  repo's own code (not the end user) sets an actual password value (a Cognito
  `AdminCreateUser`/`AdminSetUserPassword` temporary password, a demo/shared-login account
  password, a seed/fixture password for tests or sample data, or any other default), restrict it
  to alphanumeric characters plus exactly one symbol, `!` — never any other special character.
  Rationale: `!` alone satisfies Cognito's default complexity policy while avoiding
  shell-escaping, URL-encoding, CSV/JSON-escaping, and regex-special-character pitfalls once that
  password is embedded in a script, SSM parameter, `.env` file, `curl` command, or Playwright
  fixture. Does not constrain a password an end user chooses for themselves
- `steering/aws-auth-cognito.md` → "Password Policy": added a note distinguishing the account's
  complexity *policy* (this section) from a literal password *value* our code sets, pointing to
  the new `security-policies.md` rule for the latter

### Reviewed, no change needed

- Deep-reviewed every `steering/*.md`, `agents/*.json`, and `skills/**/SKILL.md` (and templates)
  for a pinned React version number or a literal default-password example. No other file pins a
  specific React version (the rest reference React generically, which already resolves through
  `tech.md`'s canonical guidance), and no other file sets a literal default password value.
  `agents/quickwork_acp_kiro.json`/`.bak` were left untouched — externally-managed ACP configs,
  never authored here. `skills/workshop-studio-workshop/` was left untouched — externally-managed
  Brazil/AIM package, not authored here

## [0.38.0] - Vendored two skills from anthropics/skills

### Added

- `skills/frontend-design/SKILL.md` + `LICENSE.txt`: aesthetic-direction guidance (palette,
  typography, motion, an "AI-generated design tells" checklist, and a writing/copy section) for
  `frontend`/`web-builder` UI work. Vendored from Anthropic's public `anthropics/skills` repo
  (Apache 2.0), with a Kiro-usage section added pointing at `react-frontend-patterns` for
  component/accessibility mechanics and noting that a saved personal UI-style rule overrides this
  skill's generic-defaults checklist. Wired into `agents/frontend.json`'s `resources`
- `skills/mcp-builder/SKILL.md` + `reference/mcp_best_practices.md` + `LICENSE.txt`: a four-phase
  guide (research/plan, implement, review/test, evaluate) for building a *new* MCP server
  (Python/FastMCP or Node/TypeScript SDK) from scratch, for when this repo's agents need to wrap
  an external API that has no existing MCP server. Vendored from the same repo, trimmed: dropped
  the three large per-language implementation-guide files and the evaluation-guide file (all
  SDK-API-surface-specific and prone to drifting stale) in favor of pointing at the live SDK docs,
  the same URLs the original skill already told you to fetch first. Kept the stable,
  protocol-level `mcp_best_practices.md` reference verbatim. Wired into `agents/master.json`'s
  `resources`, alongside its sibling `mcp-tool-discovery` (which covers using an existing server,
  not building a new one)
- README.md: skill count 18 → 20; added an "Anthropic `skills` repo (2)" row to the skills table

### Evaluated and skipped (from the same 20-skill `anthropics/skills` repo)

- `skill-creator`: a meta-skill for authoring/benchmarking skills, but its evaluation loop
  (`eval-viewer`, recursive sub-Claude runs, "Cowork") is Claude-Code/Claude.ai-specific
  infrastructure that doesn't run in this environment; this repo's own lightweight audit process
  (`skills/AWS-TOOLKIT-SKILLS-AUDIT.md`, the Round 81 cleanup pass) already covers skill lifecycle
- `claude-api`: conflicts with this repo's Bedrock-first stance — it guides calling Claude via the
  direct Anthropic API/SDK, which `steering/security-policies.md` and the `amazon-bedrock` skill
  route through Bedrock instead; adopting it risks misdirecting future agents to the wrong endpoint
- `webapp-testing`: raw-Playwright-script reconnaissance that duplicates this repo's `@playwright/mcp`
  server already configured on `frontend`/`testing`/`web-builder`, and would introduce a second,
  MCP-bypassing way to drive a browser against `steering/mcp-server-preference.md`
- `docx`, `pptx`, `xlsx`, `pdf`: legitimate Office-file generation, but need LibreOffice, pandoc,
  and Poppler installed locally plus a preinstalled npm `docx` package assumption that doesn't hold
  outside Anthropic's own sandboxed runtime; no current subagent need. Worth revisiting if a future
  task wants Word/Excel/PowerPoint/PDF output from `docs` or `architect`
- `doc-coauthoring`: a decent structured interactive doc-drafting workflow, but leans on
  Claude.ai-specific connectors (Slack/Teams/SharePoint) this repo would route through its own
  subagents instead, and overlaps with how `docs` already works; lower priority
- `canvas-design`, `theme-factory`, `web-artifacts-builder`, `algorithmic-art`, `slack-gif-creator`:
  Claude.ai-artifact-rendering or general creative skills, not a fit for an AWS infra/dev config
- `brand-guidelines`, `academy-guide`, `internal-comms`, `discernment-nudge`: Anthropic-internal
  content (their own brand/Academy/comms conventions), not applicable to this repo's domain

## [0.37.1] - Skill cleanup and optimization pass (informed by the ai.engineer "Agent Skills" talk)

### Changed

- `skills/aws-serverless-patterns/SKILL.md`: trimmed the Lambda execution-model selection section
  (added from re:Invent 2026 research) to a short framework plus a pointer at the managed AWS MCP
  server's `aws-serverless` skill, which now owns that routing logic live and auto-updating. Kept
  only the two repo-specific opinions a generic skill wouldn't encode (never provisioned
  concurrency; SnapStart covers both packaging types)
- `skills/amazon-bedrock/SKILL.md`: added a missing cross-reference to `amazon-bedrock-gateway` in
  its capability-routing table (a one-way gap — the gateway skill already pointed back)
- Standardized a `version: 1` frontmatter field across 16 skills that lacked one, for consistency
  with the 2 skills that already had it

### Added

- `skills/AWS-TOOLKIT-SKILLS-AUDIT.md`: a "Re-verification (2026-12-16)" section documenting a
  live re-check of the 2026-07-21 trim decision (still valid, `aws-serverless`/`aws-iam` still
  retrievable), a new general `aws-cdk` managed skill found (does not obsolete
  `cdk-infrastructure-patterns`'s repo-specific opinions), and `amazon-bedrock-gateway` added to
  the custom-skills KEEP list

## [0.37.0] - Remove deprecated `iam-mcp-server`, point master and security at the AWS MCP Server's skills, keep master's subagent list in step with real agent files

### Added

- `hooks-bin/sync-master-subagents.sh`: rebuilds the three subagent lists in `agents/master.json`
  (`availableAgents`, `trustedAgents`, the subagent allow rule) and the "(N available)" count in
  `welcomeMessage` from the agent files that exist. `--tracked` uses git-tracked agents only (run before
  committing so local-only agents do not leak), `--check` reports drift, `--verify` fails if a listed
  subagent has no file or is gitignored
- `validate.sh` Step 7: runs the `--verify` check so a push is blocked when master.json names a
  subagent that is not in the repo
- `agents/master.json`: "AWS SKILLS (AUTO-PULL)" routing rule. Before handling or delegating an AWS task,
  master searches `agent_skills` with `aws-mcp-server` `search_documentation` and loads the match with
  `retrieve_skill`, and passes the skill name to the subagent. Nothing is installed locally

### Changed

- `agents/master.json`: `availableAgents`, `trustedAgents` and the subagent allow rule no longer name
  `3d-printing`, `godaddy` or `accounting`, which exist only on the owner's machine and were never
  added to GitHub. Add them back locally with the sync script when those agent files exist

### Removed

- `iam-mcp-server` from `agents/security.json`. Every awslabs release fails `list_users`, `get_user` and
  `create_user` with `ctx Field required` (awslabs/mcp #1463, #4675; fix PRs closed unmerged) and the server
  is deprecated in favor of the AWS MCP Server. `security.json` now tells the agent to use `run_script` for IAM
  API calls and the `aws-iam` skill for guidance. `steering/aws-agent-toolkit.md` and `steering/tech.md` updated

## [0.36.0] - New `amazon-bedrock-gateway` skill for the preview Amazon Bedrock Gateway service

### Added

- `skills/amazon-bedrock-gateway/` (SKILL.md + 8 reference files, ~13,700 words): governs Amazon Bedrock
  model inference centrally — spend/rate limits, model access control (aliases, target filtering),
  routing/failover/circuit breakers across Bedrock and third-party endpoints, and audit logging — for the
  new, preview-only Amazon Bedrock Gateway. Opens with an explicit disambiguation table against Amazon
  Bedrock AgentCore Gateway (tool-calling for agents), since the two products share the word "Gateway" and
  are otherwise unrelated. Covers the full policy-authoring lifecycle (write → dry-run validate → simulate →
  create version → activate → roll back), authentication (`AWS_IAM` and `CUSTOM_JWT` authorizers), routing
  and third-party endpoint setup, spend/rate limit mechanics, reliability features (retries, failover,
  circuit breakers), monitoring/IAM, a full refusal-code and quota reference, and client integration (curl,
  Python, OpenAI/Anthropic SDKs, Claude Code, Codex). Sourced from an advance copy of AWS's own documentation
  ahead of its public release — the skill flags itself as preview and tells agents to re-verify against live
  AWS docs once published, rather than treating itself as a permanently authoritative source
- `agents/ai-builder.json`: loads the new skill and gets a one-line pointer in its existing Bedrock-Gateway-
  vs-AgentCore-Gateway disambiguation note, directing real Bedrock Gateway work to the skill instead of
  training data or `search_documentation` (since the service isn't in public AWS docs yet)
- `README.md`: added the skill to the skills table (17 → 18) and bumped the top-line skill count

## [0.35.9] - AWS re:Invent 2026 guidance sweep across serverless, security, observability, architecture, and AI-builder agents

### Added

- `skills/aws-serverless-patterns/SKILL.md`: Lambda execution-model selection framework (On-Demand, Durable
  Functions, Managed Instances, MicroVMs, Web Functions, all GA), SnapStart-for-containers note, API Gateway
  MCP proxy / AgentCore Gateway REST target pattern, Step Functions-as-agent-tool pattern, DynamoDB native
  vector search / bulk put items / multi-account global tables (all GA)
- `agents/data.json`: DynamoDB vector search, Aurora DSQL confirmation, Aurora PostgreSQL branching/data
  groups/S3 Tables integration (preview), Athena-on-DuckDB (preview), Redshift Serverless Express (GA)
- `agents/security.json`, `steering/security-policies.md`: AWS WAF AI Security managed rule group (GA, for
  MCP/A2A/LLM endpoints), AWS Assurance (GA, continuous compliance), the CloudTrail AgentCore/Bedrock Mantle
  data-event-selector gap, Cognito GA session management, the Agentic AI Lens (custom-lens caveat), cdk-nag's
  still-unshipped AI rule pack, and preview-flagged IAM Agent/Workload Identity, IAM Credential Broker, and
  AWS Credential Daemon
- `agents/devops.json`: CloudWatch Omni (GA), CloudWatch Observations (preview), log-query-based alarms (GA),
  AI cost governance dashboard (GA account-level), CloudWatch Coding Agent Insights (GA), AWS Ops Agent
- `agents/signals.json`: CloudWatch Omni as a complementary surface, CloudWatch Observations, Service Events
  and SLO capability updates, X-Ray's OpenTelemetry/ADOT migration (classic SDK is maintenance-mode only)
- `agents/architect.json`: "Well-Architected optimization" (preview, formerly AWS Well-Architected Agent),
  the Agentic AI Lens (custom-lens caveat), CUR 2.0 standardized `cost_analytics_` columns (GA)
- `agents/ai-builder.json`: explicit "Bedrock Gateway" (cost/budget proxy, gated preview) vs. "AgentCore
  Gateway" (tool-calling, existing) disambiguation to prevent naming confusion, the AWS Marketplace connector
  (x402 agent payments, GA), AWS Context (GA) as a grounding option alongside Managed Knowledge Bases
- `agents/greenlight.json`: named the five third-party guardrail providers now GA in AgentCore Policy
  (Lakera Guard, Netskope, Rubrik, SentinelOne, Zscaler) as context, without changing Greenlight's own scope
- `steering/kiro-cli-features-log.md`: CLI 3.7.0 (blocking `UserPromptSubmit` hook, MCP-served Skills,
  `/sandbox` file modes) and 3.8.0/3.8.1 (memory sync, Kiro reviewer preview) entries; bumped the doc's
  "through" version marker from 2.34.0 (stale) to 3.8.1
- `steering/development-quality-gates.md`: cross-referenced Kiro reviewer (`/review`, preview, capped, local
  default-agent sessions only) as a narrower-scope complement to the Code Review Checklist and
  `semantic_reviewer`
- `skills/deploy-on-aws/SKILL.md`: AWS Amplify Gen 3 (GA relaunch on Postgres+Better Auth+PostgREST) noted as
  a known alternative to this skill's CDK+`deploy.sh` default, with its new tiered pricing and lack of a
  Gen 1/2 migration path flagged
- `README.md`: GitHub MCP troubleshooting row for classic-PAT scope-based tool auto-hiding (a missing scope
  makes a tool silently disappear rather than error)

### Verified, no change needed

- AWS App Runner's new-customer sunset (April 2026): confirmed no steering/skill/agent in this repo
  recommends it, so there was nothing to correct
- React Router v8, Playwright 1.65.x, `awsdac` v0.24, aws-cdk-lib 2.278.0, cdk-nag 3.1.0: all confirmed
  current against this repo's existing guidance, no edits required
- Nova Canvas retirement and the Stability AI default in `image-gen.json`/`ai-builder.json`: reconfirmed
  accurate

## [0.35.8] - Installed the `aws-agentcore` Kiro Power and referenced it from the `greenlight` agent

### Added

- Installed the `aws-agentcore` Kiro Power (`kiro-cli powers install aws-agentcore`), per the user's choice
  (declined `strands-box`). Provides `agentcore-mcp-server` (docs search plus `manage_agentcore_runtime`/
  `manage_agentcore_memory`/`manage_agentcore_gateway`) and steering (`getting-started.md`,
  `agentcore-gateway-integration.md`, `agentcore-memory-integration.md`) for the local
  `agentcore create`/`dev`/deploy workflow

### Changed

- `agents/greenlight.json`: "OUT OF SCOPE — HAND OFF" section now references `power::aws-agentcore::steering::*`
  for optional ad hoc guidance on building a brand-new custom AgentCore agent, worded conditionally so the
  prompt stays correct on machines without the power installed; the actual build still hands off to
  `ai-builder`

## [0.35.7] - Added the `greenlight` agent for AWS Greenlight for Agents (Dogwood policy authoring and verification)

### Added

- `agents/greenlight.json`: new agent for AWS Greenlight for Agents, usable standalone (`shift+g`) and as a
  subagent from `master`. Drives the installed `greenlight-for-agents` Kiro Power's `agent-policies` skill
  for every matching request, with MCP servers (`aws-mcp-server`, `bedrock-agentcore-mcp-server`,
  `strands-agents`) scoped to general questions outside an active policy workflow. Permissions deny its own
  outbound subagent capability and require `ask` confirmation before any policy approval, deploy, or
  enforcement-apply command, matching AWS's own published guidance against running this workflow under
  `--trust-all-tools`
- `agents/master.json`: added `greenlight` to `toolsSettings.subagent.availableAgents`/`trustedAgents` and
  the subagent `permissions.rules` allow list; added routing guidance to the prompt's subagent list and
  common-workflows section
- `README.md`: added `greenlight` to the agent table (22 → 23), a new "Greenlight agent (optional,
  local-only setup)" section documenting the Kiro Power dependency, prerequisites, and preview/region/
  `--trust-all-tools` caveats, and updated the AWS MCP Server agent count (17 of 22 → 18 of 23)

### Fixed

- `agents/greenlight.json`: added `"timeout": 120000` to all three MCP server entries after live testing
  reproduced the same connection-contention timeout already fixed once in `agents/devops.json` — each of
  the three `uvx`-based servers hit the default 60000ms limit in at least one clean run when starting
  together under load

## [0.35.6] - Doc consistency fixes, Bedrock model-selection additions, Kiro CLI feature log catch-up

### Fixed

- `README.md`: corrected the skill count (17, was inconsistently 18/20), the AWS MCP Server/Context7/Bedrock
  Image MCP server table rows (several agents were missing), and the `npx` tooling requirement row (missing
  Google Drive and Shopify Dev MCP)

### Added

- `README.md`: Troubleshooting row for GitHub MCP 401/403 failures (HTTP/bearer-token transport, not a
  local stdio startup failure)
- `steering/aws-agent-toolkit.md`: explicit tool names for `well-architected-security-mcp-server`
- `skills/amazon-bedrock/references/model-selection-guide.md`: Claude Fable/Mythos 5.2 (dual-use safety
  tier), Nova 2.5 Sonic (speech-to-speech), Enterprise Frontier Safeguards (public preview)
- `steering/kiro-cli-features-log.md`: Kiro CLI 3.0.0 (V3 GA) and 3.6.0 (SubagentStop hooks, saved hook
  output, scoped `/compact`, conversation recaps) entries

## [0.35.5] - Dependency audit: replaced archived GitHub MCP server, AWS proxy package, stale tool/model references

### Changed

- `agents/master.json`, `research.json`, `devops.json`, `accounting.json`, `ios.json`: replaced the archived,
  unmaintained `@modelcontextprotocol/server-github` npm package with GitHub's official remote MCP server
  (`https://api.githubcopilot.com/mcp/`, bearer-token auth via `headers`)
- All 18 agent JSONs using `aws-mcp-server`: switched from `mcp-proxy-for-aws@latest` (loose library
  distribution) to `mcp-proxy-for-aws-cli@latest` (version-pinned CLI distribution AWS recommends for
  CLI/uvx use)
- `agents/shopify.json`: added `OPT_OUT_INSTRUMENTATION` to opt out of newly-added Shopify AI Toolkit
  telemetry in `@shopify/dev-mcp`
- `agents/signals.json`: added CloudWatch Application Signals' new dynamic-instrumentation/live-snapshot
  debugging capability to the EXPERTISE list
- `README.md`: fixed the GitHub MCP server table row (removed agents that don't actually use it, noted the
  new official-server transport) and removed GitHub from the `npx` tooling requirement row

### Fixed

- `agents/master.json`, `skills/mcp-tool-discovery/SKILL.md`: removed the dead `generate_image` tool
  reference (removed from Bedrock Image MCP 0.5.0 along with Nova Canvas); also fixed a separately-stale
  `sequentialthinking` MCP reference in the same skill file
- `skills/amazon-bedrock/references/model-invocation.md`: replaced retired Claude 3.x model ID examples
  (retired from Bedrock Nov 13–27, 2026) with current Claude Haiku 4.5/Sonnet 5.5 examples

### Added

- `steering/development-quality-gates.md`, `skills/testing-patterns/SKILL.md`: Playwright 1.65
  `useDefineForClassFields` Page Object breaking-change note
- `steering/aws-agent-toolkit.md`: disambiguation note between the AgentCore MCP server's new `web_search`
  tool and the existing Gateway Web Search connector

## [0.35.4] - Google Workspace MCP migration attempt, legacy fallback restored

### Changed

- `agents/google-workspace.json`: added the official Google Workspace MCP servers
  (`drive`/`docs`/`sheets` on `drivemcp`/`docsmcp`/`sheetsmcp.googleapis.com`) alongside
  the existing legacy `google-drive` npm server (`@piotr-agier/google-drive-mcp`). The
  official servers are fully configured (OAuth client, scopes incl. `drive.file`,
  pinned loopback redirect ports) and verified working against Google directly, but
  left `disabled: true` because Kiro CLI 3.6.0 has a confirmed bug: it never sends
  `oauth.clientSecret` during the token exchange, which Google's Desktop OAuth client
  type requires (see [kirodotdev/Kiro#12259](https://github.com/kirodotdev/Kiro/issues/12259)).
  The legacy `google-drive` server remains the active transport until that's fixed;
  flipping the two `disabled` flags is the only change needed once it ships
- `settings/cli.json`: added `chat.workflowMonitor.mouseEnabled`

### Added

- `.gitignore`: newer Kiro CLI runtime-state directories/files (`cache/`,
  `cloud-cache/`, `enterprise-management/`, `identities/`, `session-backups/`,
  `session-leases/`, `session-relationships/`, `session-image-audit.csv`,
  `secrets.json.lock`) that were previously untracked but unignored

## [0.35.3] - Removed Lambda durable function content from the reinvent agent's skills

### Removed

- `skills/reinvent-stack-toolkit/references/pitfalls.md` item 8 (durable function
  pitfalls) and every durable function mention in item 7, which now covers EventBridge
  to Lambda only. A short fail-fast note (Bedrock `max_attempts: 1`, alarm on a custom
  metric) replaces the generic part of old item 8
- `skills/reinvent-stack-toolkit/SKILL.md`: index entry 8 and the `wait_for_callback`
  mention in the shared skills paragraph

### Changed

- `README.md`: the `reinvent` agent row no longer lists Lambda Durable Functions
- `agents/reinvent.json` prompt: added a mandatory rule that the agent never proposes
  Lambda durable functions unless the user names them first
- `skills/reinvent-stack-toolkit/SKILL.md`: same rule, stated next to the shared skills
  paragraph. The shared `skills/aws-serverless-patterns/SKILL.md` keeps its durable
  functions section for the other agents

## [0.35.2] - Added async X-Ray failure visibility and durable function pitfalls to the reinvent stack toolkit

### Added

- `skills/reinvent-stack-toolkit/references/pitfalls.md` item 7: failures inside an async
  workflow (EventBridge to Lambda, durable functions) show as OK in the X-Ray trace list
  because the status comes from the API Gateway root segment. Documents the three part
  fix (record the exception on the subsegment, publish a standalone failure trace with a
  faulted root, add an X-Ray group), the filter expressions that do and do not work, and
  the CLI walk to inspect segments
- `skills/reinvent-stack-toolkit/references/pitfalls.md` item 8: Lambda durable function
  pitfalls (`EventInvokeConfig` rolls the stack back, how to fail fast without retries,
  avoiding a double failure write, tracing and metrics inside durable handlers,
  callback permissions)
- `skills/reinvent-stack-toolkit/SKILL.md`: index entries 7 and 8

### Changed

- `skills/reinvent-stack-toolkit/SKILL.md`: the observability line now points at items 7
  and 8, and the Nova row records that `amazon.nova-lite-v2:0` was reconfirmed invalid on
  2026-11-24 and how to handle a prompt that mandates it

## [0.35.1] - Removed the Amazon-internal creds-agent MCP server from version control

### Removed

- The `creds-agent` MCP server (`aim mcp start-server local-creds-agent-mcp`, an
  Amazon-internal AIM credential agent) from all 21 tracked agent JSON files —
  stripped the `mcpServers.creds-agent` block, `@creds-agent` tool entries, and
  `creds-agent/*` permission rules. `agents/accounting.json` is unaffected since
  it's already gitignored

### Added

- `steering/kiro-cli-troubleshooting.md` entry for a dead Google Drive OAuth
  refresh token ("authorization was revoked or has expired") — fix via the
  `google-drive` MCP server's `manage_accounts` tool, re-running the OAuth flow
  for the same account alias

## [0.35.0] - Consolidated per-agent hooks into one global hook, migrated 11 skills to directory form, added a capability-placement decision framework

### Added

- `steering/capability-placement.md` (manual inclusion) — decision framework for whether a
  capability belongs in a steering doc, a skill, a script/MCP tool, or a sub-agent; synthesized
  from AWS's own agent-skills and Well-Architected Agentic AI Lens guidance
- `hooks/format-on-save.json` — a single global `PostToolUse` hook replacing 17 identical inline
  `hooks` blocks previously duplicated across `accounting.json`, `ai-builder.json`,
  `architect.json`, `data.json`, `devops.json`, `docs.json`, `frontend.json`, `ios-testing.json`,
  `ios.json`, `master.json`, `quickwork_acp_kiro.json`, `security.json`, `serverless.json`,
  `shopify.json`, `signals.json`, `testing.json`, `web-builder.json`
- Explicit Kiro CLI Workflows carve-out in `steering/no-cicd.md` (Workflows are user-triggered
  and local; they are not CI/CD and were never covered by the ban's intent)
- `kiro-cli-features-log.md` entries for CLI 2.24.0 through 2.34.0

### Changed

- Migrated 11 flat-file skills to the required Agent Skills directory form
  (`skills/<name>/SKILL.md`): `aws-serverless-patterns`, `mcp-tool-discovery`,
  `email-template-rendering`, `cdk-infrastructure-patterns`, `testing-patterns`,
  `cognito-email-migration`, `personal-rules-management`, `aws-architecture-diagram`,
  `react-frontend-patterns`, `aws-diagram-png`, `deploy-on-aws` — flat `.md` skill files are not
  a recognized format, locally or in `kiro-cli --cloud`
- Moved email-template and deploy-script reference assets into their owning skill's new
  `references/` subdirectory and fixed every cross-reference to the old paths across agents,
  steering docs, and `CONTRIBUTING.md`
- Corrected stale version strings across `README.md`, `steering/AGENTS.md`,
  `steering/kiro-cli-features-log.md`, `steering/tech.md`, `steering/kiro-cli-troubleshooting.md`
- Corrected `steering/AGENTS.md`'s stale "V3 has no GA date" framing — `settings/cli.json`
  already runs `chat.agentEngine: v3`

### Fixed

- `skills/testing-patterns/SKILL.md`'s "Playwright Quick Reference" section was listing Cypress
  API calls (`cy.session()`, `cy.intercept()`, `cy.wait()`) under a Playwright heading; replaced
  with the actual Playwright equivalents

## [0.34.1] - Added a missing Pillow prerequisite and fixed a trailing-whitespace typo

### Fixed

- **`skills/aws-diagram-html/SKILL.md`** — documented the missing Pillow prerequisite (its
  reference generator imports `PIL.Image` with no prerequisite called out anywhere); tightened a
  confusing sentence in the icon-cache section that referred to a "cached" yaml file while
  describing the case where the cache is missing.
- **`agents/reinvent.json`** — removed stray trailing whitespace on the `name` line left over
  from a manual edit.
- **`.gitignore`** — added `__pycache__/` and `*.pyc` (missing entirely; caught a stray
  `.pyc` file generated while verifying the new skill's reference script).
- **`README.md`** — added Pillow to the local-tooling prerequisites table.

## [0.34.0] - New `aws-diagram-html` skill so polished, non-overlapping AWS diagrams persist in the architect agent

### Added

- **`skills/aws-diagram-html/SKILL.md`** — new skill for self-contained HTML/SVG architecture
  diagrams using the official AWS Architecture Icons (read from the `awsdac` icon cache), hand-routed
  orthogonal connectors, numbered flow steps, and an observability panel. Captures the method proven
  on the re:Imburse build: icon lookup and recoloring gotchas, card/port/lane layout rules, the
  headless Chrome render-and-inspect loop (including the `read_file` stale image cache trap), and a
  delivery quality bar.
- **`skills/aws-diagram-html/references/make-diagram-example.py`** — complete working generator,
  including `check_layout()`, which fails the run on any crossing or overlapping connector, a
  connector through a card, or a label/badge collision.

### Changed

- **`agents/architect.json`** — loads the new skill and adds a `DIAGRAMS` rule to the prompt (always
  real AWS icons, never overlapping lines, choose HTML, PNG, or draw.io by output, build from real
  infrastructure code, verify by rendering).
- **`skills/aws-architecture-diagram.md`**, **`skills/aws-diagram-png.md`** — "when to use" sections
  now point to the HTML skill.
- **`README.md`** — skill counts and the `awsdac` prerequisite row updated.

## [0.33.2] - Fixed a stale "single AWS interaction point" rule contradicted since day one

### Fixed

- **`steering/tech.md`** — the rule "AWS MCP Server is the single AWS interaction point — no
  per-service awslabs MCP servers" was contradicted by `security.json`/`devops.json` since this
  repo's first commit (both mix specialized AWS Labs MCP servers alongside the general
  `aws-mcp-server`). Verified against AWS's own Agent Toolkit documentation
  (`understanding-mcp-server-tools.html`) that the general server has no curated IAM/CloudTrail/
  Well-Architected/CloudWatch tools of its own, and confirmed via AWS Labs' deprecated-servers
  list that `iam-mcp-server`, `cloudtrail-mcp-server`, `well-architected-security-mcp-server`, and
  `cloudwatch-mcp-server` remain actively maintained, not superseded. Reworded the rule to state
  the real policy: `aws-mcp-server` is the default, a specialized server is justified only when
  it provides capability the general server lacks.

### Added

- **`steering/aws-agent-toolkit.md`** — new "Specialized AWS Labs MCP Servers — when they're
  still justified" section documenting the general server's exact tool set and the concrete test
  for adding a new per-service server in the future.

## [0.33.1] - Removed unused MCP servers; fixed dead github-MCP prompt instruction

### Removed

- **`agents/web-builder.json`, `agents/accounting.json`** — removed `bedrock-image-mcp-server`.
  Both agents' prompts delegate all image generation to the `image-gen` subagent and never
  instructed direct use of the image MCP tools, unlike `master.json`/`ai-builder.json` which do
  and were left unchanged.

### Fixed

- **11 agent prompts** (`architect`, `data`, `docs`, `frontend`, `image-gen`, `promptgen`,
  `security`, `serverless`, `shopify`, `stocks`, `web-builder`) — removed a dead "ALWAYS use the
  github MCP server for github.com operations" instruction left over from boilerplate copying;
  none of these agents actually have the `github` MCP server configured. Reworded to delegate
  github.com operations to `master` instead, which does have it configured.

## [0.33.0] - Prompts inlined for cloud sync; steering files split under the 10K sync limit

### Changed

- **13 `agents/*.json`** (`accounting`, `ai-builder`, `frontend`, `google-workspace`, `image-gen`, `ios`,
  `master`, `promptgen`, `quickwork_acp_kiro`, `serverless`, `shopify`, `signals`, `web-builder`) —
  every `"prompt": "file://../prompts/<name>.md"` reference replaced with the full prompt text
  inlined directly in the JSON. Kiro Web's Configuration Sync cannot resolve local `file://` URIs
  (the cloud sandbox has no access to `~/.kiro/prompts/`), so the indirection silently broke
  cloud-config sync. Content is unchanged — only the indirection was removed. The `prompts/`
  directory and all 12 of its files were deleted; every doc referencing the old pattern
  (`README.md`, `CONTRIBUTING.md`, `validate.sh`, `.gitignore`, two steering docs) was updated.
- **`steering/aws-standards.md` (28,985 chars) split into 4 files**, each well under Kiro Web's
  per-file sync character limit: `aws-cdk-core.md`, `aws-auth-cognito.md`,
  `aws-deploy-contract.md`, `aws-lambda-resilience.md`. Same `fileMatch` scope, same content,
  reorganized by topic. All cross-references repo-wide updated to point at the correct new file.
- **`steering/AGENTS.md` (17,679 → 8,956 chars)** — moved the Kiro CLI version-by-version feature
  changelog to a new manual-inclusion `steering/kiro-cli-features-log.md`; tightened delegation
  rules and the `subagent`/`delegate` comparison using semantic anchoring (no content dropped).
- **`steering/email-standards.md` (14,253 → 9,893 chars)** and **`steering/development-quality-gates.md`
  (10,084 → 9,834 chars)** — condensed via semantic anchoring (naming CAN-SPAM/CASL/MIME instead of
  re-describing them) and tighter prose; no rules removed.
- **`README.md`** — steering-doc count 29 → 32; specialist-subagent count corrected to 21 (was
  stale at 19/20 from prior rounds).

### Removed

- **`steering/personal-aws-deploy-target.md`** (gitignored, local-only) — removed per explicit user
  request. Never tracked in git; no repo change required for the removal itself.


### Changed

- **`agents/email-research.json`** — added a `SEARCH STRATEGY (MANDATORY)` section to the
  agent's prompt: never issue a single unfiltered/full-mailbox search (the provider rejects
  these outright on large mailboxes, confirmed live against a 10,000+ message account);
  always scope by date range, sender, keyword, or folder; decompose long date ranges into
  sequential smaller windows (e.g. weekly) rather than one wide call; on a failed/rejected
  call, narrow further and retry instead of widening; merge and dedupe results across
  windows; always report actual search coverage to the user. Live-tested against a real
  mailbox: a 30-day "invoice" search was correctly split into 5 weekly windows, with one
  failing window re-split and retried successfully.

## [0.32.0] - New optional `email-research` agent (IMAP/SMTP via MCP)

### Added

- **`agents/email-research.json`** (new) — reads, searches, and organizes an IMAP/SMTP mailbox
  via the `mcp-email-server` MCP server (`uvx mcp-email-server@latest stdio`). Ships in the
  public repo with no credentials configured — each user supplies their own
  `MCP_EMAIL_SERVER_*` env vars locally, matching the `google-workspace` agent's "optional,
  local-only setup" pattern. Defaults to `MCP_EMAIL_SERVER_ALLOWED_MUTATIONS=draft,organize`
  (no delete/send/append) until the user widens it. Shortcut `shift+e`.
- **`README.md`** — new "Email Research agent (optional, local-only setup)" section
  documenting the required env vars and the Amazon WorkMail IMAP/SMTP endpoint table per AWS
  Region; agent count 21 → 22; agent table and MCP server table rows added; intro specialist
  subagent count corrected 19 → 21 (previously stale by one, now matches the actual roster).
- **`steering/AGENTS.md`** — subagent table row added.
- **`agents/master.json`, `prompts/master.md`** (+ the gitignored, master-mirroring
  `agents/quickwork_acp_kiro.json`) — `email-research` added to the subagent roster
  (`availableAgents`/`trustedAgents`), routing hint, and welcome-message subagent count.

## [0.31.1] - web_fetch is now unrestricted for every agent

### Changed

- **16 `agents/*.json`** — removed the `web_fetch` domain-allowlist permissions rule
  (`*docs.aws.amazon.com*`, `*github.com*`, and similar `match` lists) so `web_fetch` is
  unrestricted everywhere, matching the 6 agents that already had no restriction. This was
  inconsistent legacy config, not a documented security policy.
- **`agents/quickwork_acp_kiro.json`** — also removed the redundant
  `toolsSettings.web_fetch.trusted` allowlist block (a second, separate restriction mechanism
  only this agent used alongside the permissions rule).

## [0.31.0] - Fixed the format-on-save hook, which reformatted the whole repo on every write

### Fixed

- **`agents/*.json` (14 tracked agents) + `hooks-bin/format-written-file.sh` (new)** — every
  `postToolUse` formatter hook passed `"$FILEPATH"`, which **Kiro does not set**. Hook context
  arrives as JSON on **stdin**, so the variable expanded to an empty string.

  `npx prettier --write ""` does not no-op: proven by experiment, an empty argument makes
  prettier process **every eligible file in the working directory**, and the working directory is
  the **workspace root** regardless of what was written. So every `fs_write`, anywhere,
  reformatted the whole repo. Demonstrated by writing a file in `/tmp` and watching three tracked
  files change in an unrelated git repository.

  Damage seen before it was caught: four false diffs in one session, de-indented list
  continuations and a stripped blockquote marker in hand-written markdown (changing what the
  markdown *means*), and finally a broken `biome check` in a project whose format gate it was
  supposedly helping. Until that last one it read as harmless noise — and it trained the agent to
  run `git checkout --` reflexively, which is how a genuinely unintended change gets waved
  through.

  All 23 broken hook entries across 14 agents are replaced by one call to a tested script that:
  resolves the written path from the stdin JSON (several key spellings, since the schema is
  undocumented), **does nothing at all when it cannot** (formatting everything is never the safe
  reading of "I don't know what changed"), acts on exactly one real file, skips build and
  dependency directories, dispatches to `ruff`/`shfmt`/`swiftformat`/`biome`/`prettier` by
  extension, and **never formats markdown**.

- ⚠️ **Only the `prettier` hook was destructive.** Verified: with an empty argument `ruff` exits
  with `a value is required for '[FILES]...'` and `shfmt` with `lstat : no such file or
  directory`, both changing nothing. The 10 `ruff` and 7 `shfmt` hooks had therefore never
  formatted a single file since the day they were written — broken, but harmless. Routing them
  through the script makes them do the job they claimed to do.

- ⚠️ **Markdown is now excluded on purpose.** Nothing in these projects gates markdown style, so a
  hook rewriting it imposes a format no check asks for, and prose with deliberate layout (tables,
  nested blockquotes) is exactly what it damages. That one line would have prevented every
  instance of the churn above.

### Added

- **`hooks-bin/test-format-written-file.sh`** — 23 tests. The negative cases are the ones with
  teeth: empty context, non-JSON context, a path that is not a file, a directory path, and "never
  touches a sibling file" for each supported language. The replaced hook formatted everything when
  it knew nothing, so *fails closed* is the property under test.
- `KIRO_HOOK_DEBUG=1` logs any hook payload the script could not interpret to
  `$TMPDIR/kiro-hook-unresolved.log`. The context schema is undocumented and could not be observed
  in the session that wrote this (hooks load at session start, so a config edit does not take
  effect until the next one) — this is how to confirm the path key next session.

## [0.30.9] - Removed `template-skeleton.yaml`; `reinvent` guidance is technical only

### Removed

- **`skills/reinvent-stack-toolkit/references/template-skeleton.yaml`** — deleted per user request; the annotated SAM template made builds too prescriptive. Still recoverable from this repo's git history.

### Changed

- **`agents/reinvent.json`** (inline prompt) — SKILLS now says the toolkit is for how to wire the stack, not what to build; the app's design, data model, and flow come from the build prompt. Removed the instructions to copy the template, rename `Item`/`Record`/`SUBMITTER`/`REVIEWER` nouns, and fill in the auto-resolve business rule (TIME BUDGET). Removed "templates"/"domain" wording from PRE-FLIGHT and the template sentence from OBSERVABILITY.
- **`skills/reinvent-stack-toolkit/SKILL.md`** — rewritten as technical guidance only. Dropped the "shaped like submit something, an AI or a human decides" framing and the template read-order step; each pattern file is now described by the technique it shows.
- **`references/eventbridge-publish-and-handle-pattern.py`** — docstring no longer points to the deleted template; states the Lambda permission a rule target needs instead.

## [0.30.8] - Kickoff prompt now states the hosting bucket and test URL

### Changed

- **`demo-prompts/reimburse-kickoff.md`** — added a frontend paragraph: build the React app against the deployed API, sync it to the existing `seandall-reinvent2026-website-hosting` bucket (already behind CloudFront), and give the user https://d5bldcvijpt3d.cloudfront.net/ for testing once the deployment is done. "Build and deploy everything with AWS SAM" narrowed to "the backend", since the frontend is an S3 sync, not a SAM deploy. Header comment no longer lists hosting as omitted.

## [0.30.7] - Kickoff prompt updated from the user's working version

### Changed

- **`demo-prompts/reimburse-kickoff.md`** — replaced with a cleaned-up copy of the prompt the user has been testing with. Removed the `deploy.sh` instruction (the `env.json` step now happens "after deploying"). Kept the user's additions: show any failure in the UI, build and deploy with SAM, and observability everywhere via AWS X-Ray and CloudWatch (reworded as native OpenTelemetry into X-Ray and CloudWatch, including inside the approval workflow's steps, to match the SVS343-R abstract). Merged the two failure instructions into one paragraph and fixed typos. Header comment now points to `agents/reinvent.json` instead of the removed `prompts/reinvent.md`.

## [0.30.6] - `reinvent` prompt inlined into the agent config

### Changed

- **`agents/reinvent.json`** — the `prompt` field now holds the full system prompt inline instead of `file://../prompts/reinvent.md`. Content is unchanged. The file is now written with real UTF-8 characters (em dashes) instead of `\u` escapes, 2-space indent, same key order.

### Removed

- **`prompts/reinvent.md`** — no longer used (nothing else referenced it). A backup is kept at `prompts/.reinvent.md.bak`, and the previous agent config at `agents/.reinvent.json.bak`.

## [0.30.5] - Dropped the "do not create a deploy.sh" instruction from `reinvent`

### Changed

- **`prompts/reinvent.md`** — removed the sentence telling the agent not to create a `deploy.sh` or wrapper script (added in 0.30.4). Per user: the agent won't create one unless instructed, so no mention is needed. The deploy-order sentence now reads "Deploy in this order: `sam build`, `sam deploy --express`, then build the frontend against the stack's `ApiUrl` output and sync it to the hosting bucket." No `deploy.sh` references remain in any file the `reinvent` agent loads.

## [0.30.4] - Removed `deploy.sh` guidance from the `reinvent` agent

### Removed

- **`skills/reinvent-stack-toolkit/references/deploy-sh-template.sh`** — deleted per user request; `deploy.sh` is not wanted for the SVS343-R demo.

### Changed

- **`prompts/reinvent.md`** — removed the requirement that every project have a `deploy.sh` copied from the template. The agent now runs `sam build`, `sam deploy --express`, the frontend build against the `ApiUrl` output, and the S3 sync directly, and is told not to create a `deploy.sh` or other wrapper script. Removed `deploy-sh-template.sh` from the SKILLS reference list.
- **`skills/reinvent-stack-toolkit/SKILL.md`** — removed the deploy-script step from the read order (frontend notes are now step 4).
- **`references/frontend-toolkit-notes.md`**, **`references/api-handler-pattern.py`** — removed pointers to the deleted template and a stale "pitfalls.md item 4 (deploy.sh section)" reference.
- **`demo-prompts/reimburse-kickoff.md`** — removed `deploy.sh` from the header comment; the `env.json` step now happens "after the deploy" instead of inside `deploy.sh`.

## [0.30.3] - Kickoff prompt aligned with the `reinvent` agent and the SVS343-R session abstract

### Changed

- **`demo-prompts/reimburse-kickoff.md`** — rewritten (~580 → ~330 words). Removed the local-testing paragraph (`sam local invoke`/`start-api`/local test runner), which contradicted the agent's validate-then-deploy-once policy. Removed restated agent rules (durable-function/state-machine wording, shared-layer rationale). Model ID changed from `anthropic.claude-sonnet-5` to `amazon.nova-lite-v2:0`, stated "exactly as written; access is already sorted." Extraction stays downstream of EventBridge so the request path crosses Lambda → EventBridge → DynamoDB. Added: failed receipts marked failed without retrying; local iteration support (`VITE_API_URL`, localhost CORS origin, `env.json` written by `deploy.sh`) without asking the agent to run anything; file icon instead of thumbnail for PDF/Word to keep the scope inside 7 minutes. Header comment updated to match what the agent actually enforces.

## [0.30.2] - Kickoff session code SVS343 → SVS343-R

### Changed

- **`demo-prompts/reimburse-kickoff.md`** — session code updated from `SVS343` to `SVS343-R` (header and final styling paragraph) to match the session-detail listing.

## [0.30.1] - Removed the pre-built project skeletons from `reinvent-stack-toolkit`; kickoff session code SVS304 → SVS343

### Removed

- **`skills/reinvent-stack-toolkit/references/backend-skeleton/`** and **`.../frontend-skeleton/`** — deleted both pre-built, ready-to-deploy project shells (31 files) per user request ("the skeletons can go away … kinda like cheating anyways"). The toolkit now keeps only the reference code examples: the annotated `template-skeleton.yaml`, the five handler pattern files (`api-handler-pattern.py`, `decision-handler-pattern.py`, `durable-workflow-pattern.py`, `bedrock-structured-extraction-pattern.py`, `eventbridge-publish-and-handle-pattern.py`), `deploy-sh-template.sh`, `pitfalls.md`, and `frontend-toolkit-notes.md`. Each project is now scaffolded from scratch using these references rather than copied from a shell.

### Changed

- **`skills/reinvent-stack-toolkit/SKILL.md`** — rewrote the "Read order" (removed the skeleton-first step 0; `template-skeleton.yaml` is now step 1) and reframed the skill as reference-patterns-to-scaffold-from, with an explicit note that there is deliberately no ready-to-deploy shell. Updated `frontend-toolkit-notes.md`'s described purpose to "scaffolding the frontend from scratch."
- **`prompts/reinvent.md`** — removed the warm-path/cold-path split in TIME BUDGET (there is no skeleton warm path anymore); the target is now a single 7-minute scaffold-from-references path. Rewrote the SKILLS section to point at the reference templates/patterns instead of the deleted skeleton directories, and adjusted the OBSERVABILITY line's "skeletons ship observability-free" → "reference templates ship observability-free."
- **`demo-prompts/reimburse-kickoff.md`** — session code corrected from `SVS304` to `SVS343` (both the header and the final styling paragraph).

## [0.30.0] - Removed all OTEL/OpenObserve from `reinvent`; observability now per-build via native AWS

### Removed

- **`skills/openobserve-telemetry/`** — deleted the entire skill. The `reinvent` agent no longer routes telemetry to the account's OpenObserve instance. Going forward, observability is specified per-project in the build prompt using native AWS services (OpenTelemetry into CloudWatch — ADOT layer, CloudWatch Transaction Search, Application Signals / X-Ray trace map).
- **`agents/reinvent.json`** — dropped the `skill://.../openobserve-telemetry/SKILL.md` resource and the "OpenTelemetry/ADOT observability into OpenObserve, no X-Ray" clause from the description.
- **`prompts/reinvent.md`** — removed the `OBSERVABILITY (MANDATORY)`, `X-RAY`, `OTEL COLLECTOR CONFIG`, and `IAM NOTE FOR DURABLE FUNCTIONS + OTEL` sections, the ADOT runtime-pin paragraph, the ADOT `sam local` prohibition, and the OpenObserve/OTel clauses in the expertise list, stack description, `SKILLS`, `SUBAGENT DELEGATION`, and `TIME BUDGET`. Replaced with a neutral `OBSERVABILITY` pointer: not baked in; the build prompt specifies any instrumentation.

### Changed

- **`skills/reinvent-stack-toolkit/`** — stripped the ADOT layer, `AWS_LAMBDA_EXEC_WRAPPER`/`OTEL_*` env vars, `Tracing: Active`, `AWSXRayDaemonWriteAccess`, API-GW `TracingEnabled`, and the `OtelExporterOtlpHeaders` parameter from both `template-skeleton.yaml` and `backend-skeleton/template.yaml`; removed the OpenObserve OTLP token resolution + header parameter-override from `deploy-sh-template.sh`; removed the OTel-package-shadowing and ADOT-`sam local`-hang pitfalls from `pitfalls.md` (renumbered the remaining pitfalls and all cross-references); removed the `InvocationOtelPlugin` import/decorator from `durable-workflow-pattern.py` and `backend-skeleton/src/durable_workflow/app.py`; removed the `aws-durable-execution-sdk-python-otel`, `aws-xray-sdk`, and `opentelemetry-propagator-aws-xray` deps from the five handler `requirements.txt`; updated `SKILL.md` and `backend-skeleton/README.md`. Skeletons now ship observability-free.
- **`skills/aws-serverless-patterns.md`** — removed the `reinvent`-specific ADOT runtime-pin note and the durable-function OTel-plugin paragraph (which referenced the deleted skill). Left the generic "enable X-Ray tracing" line in the Step Functions section untouched — it serves the CDK agents (`master`/`serverless`/`web-builder`), not `reinvent`.
- **`demo-prompts/reimburse-kickoff.md`** — replaced the OpenObserve observability paragraph with native OpenTelemetry-to-CloudWatch guidance (ADOT layer + Transaction Search + trace map); dropped `ADOT` from the "already enforced by the agent" boilerplate comment.
- **`README.md`** / **`skills/AWS-TOOLKIT-SKILLS-AUDIT.md`** — updated the `reinvent` row and the custom-skills inventory (Custom 12 → 11); replaced the "do not delete openobserve-telemetry" keep-note with a retirement note.

## [0.31.4] - Model defaults upgraded to 5.5 generation; call_aws removal reflected in steering/skills

### Changed

- **`settings/cli.json`** — `chat.defaultModel` upgraded `claude-opus-5` → `claude-opus-5.5` (cheaper: 2.0x vs 2.2x credit multiplier, stronger agentic coding per Kiro's model changelog). `chat.modelDefaults` migrated from `claude-sonnet-5` to `claude-sonnet-5.5`, keeping the existing `thinking: disabled` override — flagged to the user that Sonnet 5.5 has adaptive thinking on by default, so the override's original rationale may be worth revisiting.
- **`README.md`** — documented default model updated to match.

### Fixed

- **`skills/mcp-tool-discovery.md`, `skills/deploy-on-aws.md`, `steering/aws-agent-toolkit.md`, `steering/mcp-server-preference.md`** — all described `call_aws` as "deprecated, use as a fallback." AWS fully removed `call_aws` on Aug 31, 2026 (deprecated Jul 15, 2026) — it is not a usable fallback, it does not exist. Corrected all 4 to state removal explicitly and point to `run_script` as the only AWS-API-call tool; `mcp-tool-discovery.md`'s cheat-sheet row and example output (which named `call_aws` as the primary mapping) were the most actively wrong.

### Added

- **`steering/email-standards.md`** — cross-reference to the new AWS Agent Toolkit End User Messaging/SES skills (added Sep 2026, retrievable via `aws___retrieve_skill`), matching the existing `aws-auth` skill pointer style. Explicitly notes these skills cover account/channel setup only and do not override the mandatory custom-branded-template rule. No deeper changes — this repo has no multi-channel (SMS/WhatsApp) messaging usage yet.

## [0.31.3] - Untracked settings/cli.json.lock; documented lsp.json and installed user's manual reinvent edits

### Fixed

- **`.gitignore`** — added `settings/cli.json.lock` (process-specific lock file: PID + acquisition timestamp for a single running Kiro CLI session, meaningless on any other machine or even the next launch on this one — must never be committed). Removed via `git rm --cached` (file remains on disk). Caught and fixed a self-inflicted editing mistake in the same change: an earlier `str_replace` had accidentally dropped the pre-existing `models/` rule while inserting this one — restored it immediately, confirmed via `git ls-files` that `models/` (87 MB embedding-model cache) was never actually tracked, so no cleanup was needed, only prevention.
- **`README.md`** — documented `settings/lsp.json`'s local tooling dependency (per-language LSP server binaries: `typescript-language-server`, `pyright`, `rust-analyzer`, `jdtls`, `gopls`, `solargraph`, `clangd`) in the "Local Tooling Required by MCP Servers" table, since the file stays tracked and shared going forward.

### Changed

- **`agents/reinvent.json`, `skills/aws-serverless-patterns.md`, `skills/reinvent-stack-toolkit/SKILL.md`** — user's own manual edits from concurrent `reinvent` agent usage (a model-ID correction, a stray-whitespace cleanup, a description string update) committed per explicit confirmation.

### Kept as-is (user confirmed)

- **`settings/lsp.json`** stays tracked — generic, portable per-language LSP server command mappings with no personal data, same category as the already-shared `settings/cli.json`.

## [0.31.2] - Gitignore audit: untracked 3 accidentally-committed machine-local files, added tasks/knowledge_bases rules

### Fixed

- **`.gitignore`** — added `tasks/` and `knowledge_bases/` (Kiro CLI runtime state for spec-execution tracking and knowledge bases of unrelated projects on this shared machine). Neither was ever tracked in git — this closes the gap before anything could leak.
- **Repo-wide push audit**: checked every tracked top-level directory against `git ls-files` for anything that shouldn't have been committed. Found and removed 3 accidental inclusions from past sessions' `git add -A` sweeps: `settings/amazon-internal.json`, `settings/kiro_cli_theme.json`, `settings/session-response-indexing.json` — all machine-local preference/environment files, none containing secrets, matching the already-excluded `survey_state.json`/`feed_state.json` pattern. Removed via `git rm --cached` (files remain on disk) and added to `.gitignore` with an explanatory comment.
- **Secret scan**: searched all tracked files for AWS access keys, private key headers, GitHub/Slack tokens, and password-shaped values — zero matches, confirming no credentials have leaked into this public repo.

### Noted, not changed

- `settings/lsp.json` (generic language-server command mappings, no personal data) was flagged as borderline-shareable and left tracked pending user confirmation.

## [0.31.1] - New standalone `signals` agent; `quickwork_acp_kiro` rebuilt to mirror `master`

### Added

- **`agents/signals.json` + `prompts/signals.md`** (new) — standalone agent for Amazon CloudWatch Application Signals: service health audits, SLO compliance monitoring, distributed trace analysis, root cause analysis, canary failure analysis. Uses `cloudwatch-applicationsignals-mcp-server` against the default configured AWS account/profile only (never prompts for or switches accounts), plus `aws-mcp-server` for supplemental AWS calls. Explicitly denies the `subagent` capability — never used as a subagent and never delegates. Shortcut `shift+a`.
- **`README.md`, `steering/AGENTS.md`** — new agent documented; agent count 20 → 21.

### Changed

- **`agents/quickwork_acp_kiro.json`** (gitignored, machine-local) — rebuilt to functionally mirror `agents/master.json`: identical MCP servers, subagent roster, prompt, and permissions, so Amazon Quick's ACP bridge gets the same experience as `master` in Kiro CLI. Confirmed `master.json` never references `quickwork_acp_kiro` as a subagent (and still doesn't after this change).
- **`settings/cli.json`** — `chat.agentEngine` set to `v3` globally per user request, so `kiro-cli chat` defaults to the V3 agent engine without requiring `--v3` on every invocation.

### Flagged for user approval (not applied)

- `cloudwatch-mcp-server` (alarms/metrics/log analysis) was released alongside `cloudwatch-applicationsignals-mcp-server` as a companion server (July 2025 AWS announcement) and is already paired with it in `devops.json`. Not added to `signals` without explicit approval.

## [0.31.0] - Full repo validation sweep: fixed stale counts, dead agent references, inlining regression

### Fixed

- **`agents/stocks.json`** — its inlined prompt had reverted the `use_subagent` naming fix from 0.29.5 (the agent-format inlining process used a stale pre-fix snapshot). Re-applied the fix.
- **`README.md`** — agent table dropped `master-demo`/`ring` (both deleted earlier this session), count 22 → 20; steering docs count corrected to 29 (actual tracked count, already drifted before this session); skills table rewritten to match `AWS-TOOLKIT-SKILLS-AUDIT.md`'s already-corrected categorization (Custom 11 → 15, added `reinvent-stack-toolkit`, dropped removed Cypress/Playwright entries).
- **`steering/AGENTS.md`** — removed the dead `/agent master-demo` line and the `master`/`master-demo` hooks-duplication pairing.
- **`prompts/master.md`** — removed `ring` from the AVAILABLE SUBAGENTS list and COMMON WORKFLOWS (the agent's actual `availableAgents` config never listed it — this was prompt-text drift only, not a functional delegation gap).
- **`skills/deploy-on-aws.md`, `steering/aws-standards.md`** — both named the deleted `master-demo` agent as the rationale for the `deploy.sh -y` flag; reworded without the dead reference.
- **`.gitignore`** — removed a comment citing `steering/kiro-cli-v3-migration.md`, which does not exist anywhere in this repo.

### Removed

- **`prompts/master-demo.md`, `prompts/ring.md`** — orphaned prompt files left on disk after their agent JSONs were deleted earlier this session.

## [0.30.9] - Restored deploy.sh/package.json/gitignore templates after dangling-reference audit

### Fixed

- **`skills/deploy.sh.template`, `skills/package.json.template`, `skills/gitignore.template`** — restored from git history. These were deleted alongside a `reinvent`-specific cleanup, but `steering/aws-standards.md`'s MANDATORY `deploy.sh` contract, `skills/deploy-on-aws.md`, `steering/kiro-cli-troubleshooting.md`, and `prompts/ai-builder.md` still reference them for `serverless`/`web-builder`/`master`/`architect`. Confirmed `reinvent` has no reference to any of the three (it was never using the `deploy.sh` contract), so restoring them does not reintroduce it there.

### Removed

- **`skills/cypress-to-playwright-migration.md`, `skills/playwright-auth-setup.template.ts`, `skills/playwright-config.template.ts`, `skills/playwright-fixtures.template.ts`** — confirmed intentional; the Cypress→Playwright migration is complete across every project in this config, so the migration runbook and its example templates no longer serve a purpose.
- **`agents/powers-test.json`, `demo-prompts/reimburse-kickoff.md`** — removed per explicit user request; both were untracked/uncommitted test/demo artifacts with no references elsewhere in the repo.

### Changed

- **`skills/AWS-TOOLKIT-SKILLS-AUDIT.md`** — "Custom skills (KEEP)" list updated to match current disk state: dropped the removed Cypress/Playwright entries, added `reinvent-stack-toolkit`, documented the brief deletion-then-restoration of the three templates.
- **`validate.sh`** — Step 6's Cypress regression guard allow-list cleaned up to drop references to the now-deleted migration runbook/template.

## [0.29.7] - Documented 4th subagent-tool-name variant (`subagent_<agentname>`)

### Fixed

- **`steering/AGENTS.md`** — a user reported `Tool "subagent_architect" is not available` from another session. Same root cause as 0.29.5, a new confirmed variant: some sessions expose subagent delegation as one discrete tool per target agent (`subagent_<agentname>`) instead of a single generic tool. No config gap — `architect` was already correctly listed as an available/trusted subagent everywhere it should be; the orchestrator just called a tool name this session's steering hadn't documented yet. Added the variant to the naming-instability warning and recovery note.

## [0.29.6] - New `docker-standards.md` steering doc — Docker cleanup, suggest-don't-auto-run

### Added

- **`steering/docker-standards.md`** (new, `inclusion: auto`) — per user request: for Docker/Docker Compose projects, the agent may suggest `docker system prune -a --volumes` for disk-space cleanup, but must never run it proactively or on a schedule. Requires listing affected resources (`docker system df`, `docker volume ls`) and flagging volumes that look like real data before asking for explicit confirmation — consistent with this repo's destructive-action safety guardrails and `no-cicd.md` (manual, user-approved action, never wired into an automated hook). Offers the non-destructive `docker system prune` (no `-a`/`--volumes`) as a safer alternative when the user is unsure how aggressive to be.
- **`README.md`** — steering docs count 27 → 28, intro summary and Steering Docs section description updated.

### Fixed

- **Same root cause as 0.29.4, different tool.** A user reported `Tool "invoke_sub_agent" is not available` from another session. This repo's steering (`steering/AGENTS.md`) and 9 prompt files hardcoded `use_subagent` as if it were the one stable, callable name for the built-in subagent-invocation tool — but that name is not stable across sessions/CLI versions. Confirmed three distinct variants in practice: `subagent`/`use_subagent` (this repo's assumption), `orchestrate_subagent` (this session's actual tool list), and `invoke_sub_agent` (the user's reported error).
- **`steering/AGENTS.md`** — the "subagent vs delegate" table and surrounding guidance no longer present `subagent`/`use_subagent` as literal callable strings. Added an explicit warning listing the confirmed name variants and a recovery procedure (check the session's actual available tools; don't retry the same literal string) mirroring the AWS MCP Server fix in `aws-agent-toolkit.md`.
- **`prompts/accounting.md`, `ai-builder.md`, `image-gen.md`, `master.md`, `promptgen.md`, `shopify.md`, `stocks.md`, `web-builder.md`** — rewrote every "...using the use_subagent tool" directive to describe delegation by capability/intent instead, with a pointer to `steering/AGENTS.md` for the naming caveat.

## [0.29.4] - Fixed "Tool is not available" errors for AWS MCP Server calls

### Fixed

- **Root cause of recurring `Tool "aws___search_documentation" is not available` (and equivalent) errors**: `steering/aws-agent-toolkit.md` and downstream files (`prompts/reinvent.md`, `skills/deploy-on-aws.md`, `skills/cdk-infrastructure-patterns.md`, `skills/aws-serverless-patterns.md`, `skills/mcp-tool-discovery.md`, `skills/openobserve-telemetry/SKILL.md`, `steering/aws-standards.md`, `steering/mcp-server-preference.md`) instructed agents to call AWS MCP tools by hardcoded literal names (`aws___search_documentation`, `aws___retrieve_skill`, etc.), contradicting `skills/mcp-tool-discovery.md`'s own rule to resolve tool names via `tool_search` rather than hardcoding. The AWS MCP Server's tools resolve under different callable forms depending on the session (bare `aws___x` vs. fully-qualified `mcp_aws_mcp_server_aws___x`), so hardcoding either one fails intermittently even when the capability exists.
- **Live-verified the fix this session**: reproduced the exact failure (`aws___search_documentation` → "not available"), then confirmed the fully-qualified form succeeds — the recovery procedure added below is not theoretical, it's the tested fix for the reported error.

### Added

- **`steering/aws-agent-toolkit.md`** — new "Resolving the correct tool name (MANDATORY)" section: on any "Tool is not available" error, resolve via `tool_search` first (never retry the same literal string), try the other naming convention once if the tool_search-confirmed name also fails, verify the server itself is alive via a trivial tool call before concluding it's broken, and never fabricate a workaround. Reworded the tool list to present names as identifiers to discover, not literal strings to hardcode.

### Changed

- **`prompts/reinvent.md`, `skills/deploy-on-aws.md`, `skills/cdk-infrastructure-patterns.md` (×2 spots), `skills/aws-serverless-patterns.md`, `skills/mcp-tool-discovery.md`, `skills/openobserve-telemetry/SKILL.md`, `steering/aws-standards.md` (×2 spots), `steering/mcp-server-preference.md`** — all hardcoded `aws___x` tool-name mentions rewritten to reference the tool by its short name with a pointer to `steering/aws-agent-toolkit.md`'s resolution procedure, instead of presenting a literal string as directly callable. Historical `CHANGELOG.md`/`CHANGES.md`/`AWS-TOOLKIT-SKILLS-AUDIT.md` entries left unchanged (append-only history).

## [0.29.3] - Removed Amazon Nova Canvas guidance (AWS retirement); Stability AI models only, us-west-2

### Fixed

- **AWS is retiring Amazon Nova Canvas** (Legacy since 2026-03-30, full EOL 2026-09-30 — confirmed via AWS docs and the `bedrock-image-mcp-server` tool descriptions' own deprecation notices) — its recommendation as an image model has been removed everywhere it appeared: `prompts/image-gen.md`, `prompts/ai-builder.md`, `prompts/master.md`, `agents/image-gen.json` (description + welcome message), `README.md`, `steering/AGENTS.md`.

### Changed

- **`prompts/image-gen.md`** — rewritten to Stability AI only: model selection table now maps use case → the correct `generate_image_*`/edit/upscale tool (`_ultra`, `_sd35`, `_core`, plus editing/upscaling tools), replacing the old Nova-vs-SD35 table. Added a `Regional constraint` section confirming (via AWS's official regional-availability docs) that Stable Image Ultra, SD 3.5 Large, and Stable Image Core are **`us-west-2`-only** on Bedrock — some editing/upscaling tools have wider availability (`us-east-1`/`us-east-2`/`us-west-2`), but this agent keeps everything on `us-west-2` for consistency. Confirmed all 6 `bedrock-image-mcp-server` MCP configs (`accounting`, `ai-builder`, `frontend`, `image-gen`, `master`, `web-builder`) already set `AWS_REGION=us-west-2` — no config change needed there.
- Historical `CHANGELOG.md` entries describing past Nova Canvas additions were left unchanged (append-only history, not a living doc).

## [0.29.2] - `reinvent` fixed frontend hosting infrastructure (existing CloudFront/S3, no new distributions)

### Added

- **`prompts/reinvent.md`** — `FRONTEND HOSTING (FIXED INFRASTRUCTURE — MANDATORY)` section, scoped only to `reinvent`: every project's React UI is hosted at the pre-existing CloudFront distribution `https://d5bldcvijpt3d.cloudfront.net/` backed by the existing S3 bucket `seandall-reinvent2026-website-hosting` (caching off). Never create a new S3 bucket or CloudFront distribution for hosting in a project's SAM template — reference the existing bucket instead. Deploy step is always `aws s3 sync ./build s3://seandall-reinvent2026-website-hosting --delete`. Other agents (`serverless`, `web-builder`) are unaffected and continue creating their own distributions per project.

## [0.29.1] - Corrected `openobserve-telemetry` SSM scheme to match the source doc exactly

### Fixed

- **`skills/openobserve-telemetry/SKILL.md`**, **`prompts/reinvent.md`** — the previous round invented `/reinvent/otel/otlp-endpoint`, `/reinvent/otel/otlp-headers`, `/reinvent/otel/org` SSM paths that do not exist in the source doc. Corrected to match `SENDING-TELEMETRY.md` exactly: a single SSM `SecureString` parameter (`/openobserve/otlp-basic-token`) for the auth token; the OTLP endpoint is derived live from `aws cloudformation describe-stacks --stack-name OpenObserveEksDemoStack-us-east-1` each build/deploy rather than cached in a second SSM parameter (the CloudFront domain can change); `org` (`default`) is a fixed constant in the API path, never a stored parameter.

## [0.29.0] - New `openobserve-telemetry` skill; `reinvent` X-Ray guidance corrected

### Added

- **`skills/openobserve-telemetry/SKILL.md`** — new custom skill built from the user's own account-verified OpenObserve instructions. Covers SSM-backed connection details, a connectivity check, ADOT Lambda instrumentation, API Gateway trace continuity, CloudWatch→Firehose log delivery, naming/tagging conventions, account-specific constraints (7-day retention, 24h late/future data rejection, sampling), a definition-of-done checklist, and troubleshooting. Wired into `agents/reinvent.json` as a `skill://` resource and required by `prompts/reinvent.md`'s `OBSERVABILITY` section on every build.

### Fixed

- **`prompts/reinvent.md`** — corrected overly broad "do not enable X-Ray" guidance from 0.28.6–0.28.8. The account's real OpenObserve setup requires `Tracing: Active` on API Gateway stages for X-Ray's trace-ID header propagation (`X-Amzn-Trace-Id`); without it, API Gateway and Lambda traces split into two disconnected traces. Added an explicit `X-RAY:` section distinguishing "no X-Ray backend/console" (still true) from "X-Ray propagation on API Gateway is required" (previously missing/contradicted).

### Changed

- **`skills/AWS-TOOLKIT-SKILLS-AUDIT.md`** — marked `openobserve-telemetry` as a permanent custom-skill keep; it documents this account's own live deployment and has no AWS Agent Toolkit equivalent.
- **`README.md`** — skills count 16 → 17, table and intro summary updated.

## [0.28.8] - `reinvent` OTel collector config sourced from SSM Parameter Store

### Added

- **`prompts/reinvent.md`** — `OTEL COLLECTOR CONFIG (SSM)` section: OpenObserve OTLP endpoint/auth resolved from SSM Parameter Store at build/deploy time instead of being asked for each session or hardcoded. Flat, shared paths (no per-project namespace): `/reinvent/otel/otlp-endpoint` (`String`), `/reinvent/otel/otlp-headers` (`SecureString`), `/reinvent/otel/org` (`String`, optional). The secure header value is never printed, logged, or hardcoded — resolved via SSM at deploy time.

## [0.28.7] - ADOT/X-Ray IAM nuance documented; dangling skill paths + stale .bak files cleaned up

### Fixed

- **`agents/master-demo.json`, `agents/serverless.json`, `agents/architect.json`** — removed dangling `skill://` resource entries pointing at skill directories deleted in the 2026-07-21 toolkit-skills audit (`aws-serverless`, `connecting-lambda-to-api-gateway`, `connecting-lambda-to-dynamodb`, `debugging-lambda-timeouts`, `aws-messaging-and-streaming`, `routing-traffic-with-route53-and-cloudfront`, `aws-cloudformation`, `aws-billing-and-cost-management`); kept only entries confirmed still present on disk.

### Changed

- **`prompts/reinvent.md`** — added an `IAM NOTE FOR DURABLE FUNCTIONS + OTEL` section: AWS's Durable Execution SDK OTel auto-instrumentation plugins require `Tracing: Active` + `AWSXRayDaemonWriteAccess` purely for internal trace-ID plumbing (not for using X-Ray as a backend); documents the alternative manual `AWSOpenTelemetryDistro*` + plain OTLP setup that avoids the X-Ray IAM dependency entirely.

### Removed

- **`agents/*.bak*`** (28 files) — stale local-only backup files, none tracked in git.

## [0.28.6] - `reinvent` observability moved to OpenTelemetry/OpenObserve, X-Ray removed

### Changed

- **`prompts/reinvent.md`** — `OBSERVABILITY` section rewritten: mandatory OpenTelemetry via the ADOT Lambda layer on every function, exporting traces/metrics via OTLP to OpenObserve (already installed on the target account). Removed all AWS X-Ray requirements — CloudWatch Logs already reach OpenObserve via an existing Kinesis Data Firehose pipe, and ADOT/OTLP covers traces and metrics directly, making X-Ray a redundant, separately-billed tracing backend with no consumer here. Scrubbed leftover X-Ray mentions from the expertise list and delegation line; the two remaining mentions are intentional "do not enable X-Ray" exclusions.
- **`agents/reinvent.json`** / **`README.md`** — description/row updated to "OpenTelemetry/ADOT observability into OpenObserve, no X-Ray."

## [0.28.5] - `reinvent` made fully self-contained, no subagents, X-Ray/ADOT mandatory

### Changed

- **`prompts/reinvent.md`** — removed all subagent delegation (`frontend`, `data`, `testing`, `devops`, `security`, `docs`, `image-gen`); the agent now builds the React UI, DynamoDB modeling, and everything else itself, closer to `master-demo`'s single-agent design. `frontend` was cut in addition to `testing` because it bundles Playwright directly in its own MCP servers — keeping frontend delegation would have transitively reintroduced the E2E tooling the user explicitly banned. Replaced the removed `devops` delegation with mandatory direct guidance: enable AWS X-Ray active tracing on every Lambda function and API Gateway stage, and integrate the ADOT Lambda layer into every function, on every build. Added a `TESTING:` section banning Playwright/Cypress/E2E browser testing outright — verification is via curl/`sam local invoke`/`sam local start-api`.
- **`agents/reinvent.json`** / **`README.md`** — description/row updated to "No subagents; X-Ray/ADOT observability built in."

## [0.28.4] - `reinvent` scoped to exact user stack, Bedrock/EventBridge/Step Functions removed

### Changed

- **`prompts/reinvent.md`** — rewritten to the user's exact stack: React UI on S3/CloudFront, API Gateway, Lambda Durable Functions for all compute, DynamoDB, CloudWatch/X-Ray/OpenTelemetry observability, SAM for IaC and local testing. Removed Amazon Bedrock, EventBridge, and the Step Functions-vs-Durable-Functions routing rule added in 0.28.3 — none are part of this agent's stack. Added an explicit instruction not to introduce out-of-stack services/tools without an explicit per-project request. Added S3/CloudFront and X-Ray, which were part of the stated stack but missing from the prompt. Dropped the `ai-builder` subagent delegation line (no AI features in scope).
- **`agents/reinvent.json`** / **`README.md`** — description/table row updated to the trimmed stack.

## [0.28.3] - `reinvent` agent made AWS-SAM-only, Durable Functions skill wired in

### Changed

- **`prompts/reinvent.md`** — removed all AWS CDK mentions ("SAM or CDK", "CDK when appropriate"); AWS SAM is now the agent's sole, non-negotiable infrastructure-as-code tool. Added Lambda Durable Functions and Amazon Bedrock integration to the expertise list. Added a `SKILLS:` section directing the agent to retrieve the AWS Agent Toolkit's `aws-serverless` (core) and `aws-lambda-durable-functions` (specialized) skills on demand via `aws___retrieve_skill` — no standalone "AWS SAM" skill exists in the toolkit catalog, so SAM guidance is sourced from the `aws-serverless` core skill.
- **`agents/reinvent.json`** — description updated to drop "SAM" ambiguity in favor of explicit AWS-SAM-only framing.
- **`README.md`** — `reinvent` agent table row updated to "AWS SAM only".

## [0.28.2] - Installation section moved to top; AI-assisted install is primary

### Changed

- **`README.md`** — new `## Installation` section directly after the intro (before Prerequisites/Local Tooling): the 🚀 AI-assisted install (open by default) is the primary path, 📦 Manual Installation follows, and the macOS one-shot script stays under Local Tooling as a fallback. Previously the install blocks sat below the tooling table.

## [0.28.1] - Zero-clone AI-led install

### Changed

- **`README.md` — "Quick Install Using Your AI Agent" rewritten for zero manual cloning.** The user now just runs `mkdir -p ~/.kiro && cd ~/.kiro` and starts Kiro; the agent acquires the repo itself (temp-dir git clone, GitHub API/raw fallback) and performs a **NON-DESTRUCTIVE merge** with any existing Kiro config: fresh setups copy everything + initialize git for future pulls; existing configs get only missing files, with per-file keep-mine/take-repo/merge questions on conflicts. Explicit never-touch list (personal steering/agents, accounting files, runtime state; `settings/cli.json` merges missing keys only). Validation, MCP-key, and research steps retained (now steps 3–6); ends with a merged-vs-kept-vs-skipped report and temp-clone cleanup.

## [0.28.0] - Legacy agents converted to V3; full config now dual-format

### Added

- **V3 Markdown conversions for the 4 recovered legacy agents** — `agents/{stocks,shopify,reinvent,promptgen}.md`, following current conventions (delegator tool tags, trimmed resources, MCP `timeout: 180000`, `permissions.rules`). Bodies folded in from the legacy prompts (inline for `stocks`; `prompts/{shopify,reinvent,promptgen}.md` for the rest). `sync-agents.py` regenerated their V2 `.json` — **all 22 agents now exist in both engines**.

### Changed

- `README.md` — Agents table 18 → **22** (+4 rows); intro count updated (20 specialist subagents).
- `.gitignore` — `agents/v2-backup/` is now ignored entirely (machine-local pre-migration backup; contains stale configs + the personal accounting agent; the V2 retirement plan deletes it eventually).

### Verified

- `./validate.sh` → **22 V3 agents validate**, parity OK, self-test passed, safe to push. V2 `agent list` no warnings. V3 startup: **22 registered, 0 parse failures** (stocks/shopify/reinvent/promptgen all confirmed registered).

## [0.27.0] - Steering slim-down, toolkit-skills retirement, sync self-test, V2 retirement plan

### Fixed

- **Restored 4 legacy V2 agents** (`stocks`, `shopify`, `reinvent`, `promptgen`) that were accidentally dropped during the Jul-18 V3 migration — the `.json` were moved to `v2-backup/` but never got `.md` conversions, so a commit would have silently deleted them from the repo. Restored from git HEAD as V2-only agents (convert to `.md` later if they should exist in V3).
- **`README.md` version line** was stale at 0.10 since June — synced to **0.27** (matches CHANGELOG).

### Changed

- **Steering slim-down (always-loaded context reduction):** split `development-workflow.md` (13.2KB, always) into a lean always-loaded core (6.7KB — interaction rules: no time estimates, timestamps, specs, TODO, response format, doc sync, settings confirmation, staging) plus a new **`steering/development-quality-gates.md`** (`auto`) holding the build/test/lint detail (daily maintenance, pre-deployment gate, Playwright standards, testing patterns, docs requirements, review checklist). Demoted `structure.md` and `product.md` from `always` to `auto`.
- **Retired 14 vendored AWS Agent Toolkit skills** (owner-approved per `skills/AWS-TOOLKIT-SKILLS-AUDIT.md`): aws-serverless, aws-observability, aws-iam, aws-cloudformation, aws-billing-and-cost-management, aws-messaging-and-streaming, securing-s3-buckets, creating-secrets-using-best-practices, setting-up-cloudwatch-alarm-notifications, troubleshooting-application-failures, debugging-lambda-timeouts, connecting-lambda-to-api-gateway, connecting-lambda-to-dynamodb, routing-traffic-with-route53-and-cloudfront. The managed AWS MCP Server (GA) serves equivalents on demand via `aws___retrieve_skill` / Agent SOPs. Kept: `amazon-bedrock` (locally extended), `mcp-tool-discovery`, all 11 custom skills, 3 iOS reference skills. Audit doc marked EXECUTED; README skills table now 16 (11 custom + 2 toolkit + 3 iOS).
- **`steering/kiro-cli-v3-migration.md`** — added a **V2 Retirement Plan** with an explicit trigger (V3 announced GA/default in the changelog) and a 6-step sunset procedure (delete generated `.json`/`prompts/`, `v2-backup/`, simplify sync/validate, handle the 4 V2-only legacy agents).

### Added

- **`tests/test_sync_agents.py`** — stdlib-only self-test for `sync-agents.py` (generation + MCP conversion, V2-only field preservation, drift detection in `--check`, prompt-body drift). `sync-agents.py` now honors a `KIRO_DIR` env override for testability. Wired into `validate.sh` as **Step 3.5**.

### Verified

- Self-test 4/4 pass; `./validate.sh` all green (18 agents, parity, self-test, privacy); V2 `agent list` no warnings; V3 startup 18 registered / 0 failures / 0 steering warnings.

## [0.26.0] - Agent effectiveness overhaul: context de-dupe, least-privilege tools, single-source sync

### Added

- **`sync-agents.py`** (new, repo root) — the V3 `agents/*.md` are now the **single source of truth**. The script regenerates each agent's V2 `agents/<name>.json` (description, welcomeMessage, keyboardShortcut, mcpServers with V3-only `timeout` fields stripped + `disabled: false`, `prompt` → `file://~/.kiro/prompts/<name>.md`, resources) and writes `prompts/<name>.md` from the `.md` body (de-dupes the prompt text). V2-only fields (`tools`, `toolsSettings`, `hooks`, `allowedTools`) are preserved. `--check` mode reports drift.
- **`validate.sh` Step 1.5** — V2/V3 parity check (`sync-agents.py --check`); validation fails on any drift.
- **`hooks/guardrails.json`** (new) — V3 agent-action hooks: `destructive-shell-guard` (PreToolUse on shell: one-line teardown guardrail appended to context) and `log-changes-round` (Manual trigger: on-demand CHANGES.md round logging per `steering/change-logging.md`).

### Changed

- **All 18 V3 agents — context de-dupe (payload reduction):** removed `file://~/.kiro/steering/*.md`, `file://AGENTS.md`, and all `skill://` entries from `resources` (kept `file://README.md`). Steering/skills/AGENTS.md are auto-inherited defaults since CLI 2.7; the explicit glob double-loaded steering into every request (a confirmed contributor to ~772KB payloads and `InternalServerException`s) and defeated per-doc `inclusion` modes (`fileMatch` iOS docs were loading into every agent). Synced to the V2 JSON.
- **All 18 V3 agents — least-privilege tool tags:** replaced blanket `tools: ["*"]` with role-appropriate sets — orchestrators (master/web-builder/ai-builder) keep the full set; delegating builders (ios, ring, image-gen, testing) get `[read, write, shell, web, subagent, knowledge, todo_list, @mcp]`; non-delegating builders drop `subagent`; `research` drops `write`/`shell`; `google-workspace` is `[read, knowledge, todo_list, @mcp]`. V2 JSON keeps its own access model (`["*"]` + `toolsSettings`).
- **All stdio MCP servers in `.md` agents** — added `timeout: 180000` (handshake) so first-run `uvx`/`npx` package downloads don't time out (V3 default is 60s; matches V2's `mcp.noInteractiveTimeout`).
- **Welcome messages** — dropped the hardcoded, drift-prone "(N available)" subagent counts.
- **`agents/master.json`** — removed the machine-local `creds-agent` MCP server + `@creds-agent` tool refs that had leaked into the shared config (it was failing to connect in logs; machine-specific).
- **`README.md`** — AI-tips now document the canonical-`.md` + `./sync-agents.py` workflow; install prompt updated to match.
- **`steering/kiro-cli-v3-migration.md`** — side-by-side section now documents the sync workflow.

### Verified

- `./validate.sh` → 18 V3 agents validate, **parity OK**, all JSON parse, privacy guard clean, "Safe to push".
- V2: `agent list` — no warnings; all agents listed. All 18 generated JSON pass `kiro-cli agent validate`.
- V3 startup: 18 registered, 0 parse failures, 0 steering/skill warnings, 0 hook errors; both hooks files valid v1 schema.

## [0.25.2] - Dual-format (V2+V3) AI-agent install prompt

### Changed

- **`README.md` — "Quick Install Using Your AI Agent" prompt rewritten** for the dual-format era. The old prompt only asked the agent to "review" the config and research changelogs; the new one is a 5-step install/verify contract: (1) install prerequisites, (2) verify BOTH engines' files are present (`agents/*.json` for V2, `agents/*.md` for V3, `hooks/formatters.json`, steering/skills/prompts/settings), (3) validate both engines — `./validate.sh`, V2 `agent list` (no warnings), V3 startup log check (`Registered user profile` per agent, zero `Failed to parse`) with the two known V3 pitfalls called out, (4) MCP API-key handling that keeps `.json` + `.md` in sync and treats the google-workspace OAuth file as optional, (5) propose-only changelog/Agent-Toolkit research. Ends with a required status report.
- **`README.md` — Manual Installation** `cp` line now includes `hooks/` (was omitted, so manual installs missed the V3 global formatter hooks).

## [0.25.1] - Deep review against latest V3 docs; fix silent no-op formatter hooks

### Fixed

- **`hooks/formatters.json` was silently doing nothing in V3.** The hooks used `PostToolUse`/`fs_write` with V2's `$FILEPATH` env var, which V3 does not populate — per the current V3 hooks doc, command hooks receive the file path via the **`{{filePath}}` template variable on file-related triggers**. Rewrote all 4 formatters to the documented shape: `PostFileSave` trigger + file-extension regex matchers (`\.py$`, JS/TS/CSS/HTML/JSON/MD/YAML, `\.sh$`, `\.swift$`) + `{{filePath}}` + explicit timeouts. Updated `steering/kiro-cli-v3-migration.md` to match.

### Verified against latest docs (2026-07-21)

- CLI changelog: 2.13.0 (Jul 17) is still the latest public release — no newer versions to absorb; docs pages current as of Jul 1/Jun 17.
- Agent schema: all 18 `.md` agents match the current spec (quoted `tools: ["*"]` / tag lists, `permissions.rules` object, inline `mcpServers` incl. the Ring remote HTTP server). V3 startup: 18 registered, 0 failures, 0 hook errors. `./validate.sh` green.

## [0.25.0] - V2 and V3 agents run side by side

### Changed

- **Both engines now work from one directory.** Copied the 18 active agents' V2 `.json` back to `~/.kiro/agents/` (top level) alongside the V3 `.md`: `kiro-cli chat` (V2) loads the `.json`; `kiro-cli chat --v3` (V3) loads the `.md` and ignores the `.json`. **Verified**: V2 `agent list` shows all 18 agents; V3 registers all 18 with 0 parse failures and 0 `.json`/name conflicts. Keep an agent's `.json` and `.md` in sync when editing.
- Fixed a V2 duplicate keyboard shortcut — `agents/ios-testing.json` `ctrl+9` → `shift+t` (matches the V3 `ios-testing.md`; `devops` keeps `ctrl+9`). Cleared the `agent list` "shortcuts disabled" warning.
- `validate.sh` — JSON syntax check now includes top-level `agents/*.json`; privacy guard extended to `agents/v2-backup/{accounting.json,personal-*.json}`.
- `.gitignore` — ignore `agents/v2-backup/accounting.json` + `agents/v2-backup/personal-*.json` (the local accounting agent sat uncovered in the backup dir and would have leaked on commit), and `agents/*_acp_*.json` (externally-managed ACP agent configs like the auto-generated `quickwork_acp_kiro.json` — machine-specific, not part of the shared config).
- `steering/kiro-cli-v3-migration.md` — documented the side-by-side V2/V3 layout.

## [0.24.1] - V3 runtime-error troubleshooting

### Added

- **`steering/kiro-cli-troubleshooting.md` — "Kiro CLI V3 Runtime Errors"** section. Documents the `BedrockValidationError: Invalid additionalModelRequestFields: property 'reasoning' …` error (cause: `chat.enableThinking: true` sends a `reasoning` field to a non-reasoning model after a `/model` switch, e.g. `gpt-5.6-sol`; fix: use a reasoning-capable model or disable thinking — likely a Kiro V3 gap) plus the other common transient errors (web_search no-results, large-context stream failures, relative-path tool calls, Bedrock InternalServerException, local `creds-agent` MCP disconnect). Diagnosed from `~/.kiro/logs`; **no agent/config file change required** — the reasoning error is model-selection, not a config defect.

## [0.24.0] - Amazon Ring integration subagent (V2 + V3)

### Added

- **`ring` subagent** in both engines — `agents/ring.md` (V3), `agents/v2-backup/ring.json` (V2), and the shared prompt `prompts/ring.md`. Specialist for building Amazon Ring integrations: Ring App Store apps, device APIs (cameras/doorbells/alarm), events/webhooks, and auth. Shortcut `shift+r`.
  - **Required MCP server**: `ring-appstore-knowledge-mcp-server` (remote `type: streamable-http`, `https://knowledge.appstore-mcp.ring.amazon.dev/mcp`) as the mandatory source of truth, plus `context7`, `github`, and `aws-mcp-server`.
  - **Verified**: V3 registers it as a profile (18 agents total, 0 `ProfileLoader` parse failures — the `streamable-http` MCP field is accepted); the V2 JSON passes `kiro-cli agent validate` (rc=0).
- Wired `ring` into `master` so it's delegatable: V3 `agents/master.md` AVAILABLE SUBAGENTS + COMMON WORKFLOWS (welcome count 15 → 16); V2 `agents/v2-backup/master.json` `availableAgents` + `trustedAgents` (welcome count → 16).

### Changed

- `README.md` — added `ring` to the agent table (now 18 agents; 15 specialist subagents).

## [0.23.0] - Fix V3 migration (bare-star YAML bug), V3-aware validate.sh, Kiro 2.13

### Fixed

- **All 17 agents failed to load under V3** — the migration wrote `permissions:` as a bare **array**, but V3's schema requires an **object with a `rules:` list** (`ZodError: Expected object, received array`, confirmed in `~/.kiro/logs/*/kiro.log` `[ProfileLoader] Failed to parse`). Rewrapped every agent's rules under `permissions.rules`. **This was the actual reason agents weren't showing in V3** — verified all 17 now register (`[ProfileLoader] Registered user profile: …`).
- Removed the redundant `agents/v3-preview/` prototype (superseded by the real V3 agents; it also threw parse warnings).
- Quoted `description:` values in steering docs with unquoted colons (`aws-standards.md`, `tech.md`, `security-policies.md`, `development-workflow.md`, `product.md`, `python-standards.md`, `structure.md`) — V3's strict frontmatter parser rejected them, so those steering rules silently weren't loading.
- Added YAML frontmatter (`name` + `description`) to 3 iOS skills (`amazon-location-service`, `amazon-polly-generative`, `cognito-passkey-auth`) that were missing it, so they load as `skill://` resources.
- **13 V3 agents failed to load** because they used `tools: [*]` (bare star) — invalid YAML (a bare `*` is parsed as an alias, so the frontmatter fails and V3 silently rejects the agent). Quoted to `tools: ["*"]` in `architect`, `data`, `devops`, `docs`, `frontend`, `google-workspace`, `image-gen`, `ios`, `ios-testing`, `research`, `security`, `serverless`, `testing`. **This was the root cause of `kiro-cli chat --v3` not working.** All 17 agents now parse (verified with a YAML parser).
- **`steering/kiro-cli-v3-migration.md`** actually _recommended_ the invalid `tools: [*]` — corrected to `tools: ["*"]` with a bare-star warning; fixed the backup location (`agents/v2-backup/`), documented the correct invocation (`kiro-cli chat --v3` / `--agent-engine v3`), and noted that `agent list` / `agent validate` are V2/JSON-only (they can't see `.md` agents — expected, not the bug).
- **`validate.sh`** Step 1 globbed `agents/*.json`, which now matches nothing (agents are `.md`; JSON moved to `v2-backup/`) — so it silently validated zero agents. Rewrote Step 1 to parse each `agents/*.md` YAML frontmatter + tool tags; Step 2 now also checks `hooks/*.json` and `v2-backup/*.json`; privacy guard extended to `agents/personal-*.md` + `agents/accounting.md`.

### Changed

- `.gitignore` — ignore `agents/personal-*.md` and `agents/accounting.md` (V3 local-only agents).
- `validate.sh` — Step 1 now also fails if an agent's `permissions` isn't an object with a `rules:` list (catches the array regression that broke V3 loading).
- Version bumps **2.10 → 2.13** (`README.md`, `steering/AGENTS.md`, `steering/tech.md`, troubleshooting) + feature notes for 2.11 (MCP auth management), 2.12 (expanded MCP OAuth), 2.13 (introspect subagent + **global hooks in `~/.kiro/hooks/`** — what makes `formatters.json` apply everywhere). AGENTS.md now reflects the **completed** V3 migration and the correct `kiro-cli chat --v3` invocation (was "stay on 2.x").
- `steering/kiro-cli-troubleshooting.md` — new "Kiro CLI V3: agents don't load" entry (bare-star YAML, wrong command, agent location).
- `README.md` — added `ios` + `ios-testing` to the agent table (now 17 agents); noted iOS steering docs (21).

### Validated

- iOS agents (`ios.md`, `ios-testing.md`) and the 4 iOS steering docs (`ios-standards`, `ios-audio-standards`, `ios-carplay`, `ios-offline-patterns`) parse and follow best practices (proper `fileMatch` frontmatter, Swift 5.9+/SwiftUI/MVVM patterns). No keyboard-shortcut conflicts across the 17 agents. `hooks/formatters.json` is valid V3 (v1 schema, PascalCase `PostToolUse`). `./validate.sh` → all 17 V3 agents validate, safe to push.

## [0.22.0] - Prefer L2/L3 CDK constructs over L1

### Added

- **`steering/aws-standards.md`** — new "Construct Level (MANDATORY) — prefer L2/L3 over L1" rule: whenever guidance, a snippet, or generated code reaches for an L1 `Cfn*` construct, first verify whether the current `aws-cdk-lib` now ships an L2/L3 for that resource (via `aws___search_documentation` / PyPI / API reference) and propose the higher-level construct instead. Only fall back to L1 when no L2/L3 exists; re-check on every CDK upgrade. Documents the current L1-only exception (`aws_resourcegroups.CfnGroup` — no L2 as of CDK 2.260).
- **`skills/cdk-infrastructure-patterns.md`** — same rule added to the Rules list, plus an L1 note on the `CfnGroup` snippet explaining it's L1 only because no L2 exists yet.

## [0.21.0] - Migrate myApplications/AppRegistry → AWS Resource Groups; Kiro 2.10 alignment

AWS announced (2026-06-30) that **Service Catalog – Application Registry** and **myApplications** move to **maintenance** on 2026-07-30. Recommended replacement: **AWS Resource Groups** (tag-based). Migrated the config accordingly.

### Changed

- **`steering/aws-standards.md`** — replaced the "AWS AppRegistry (MANDATORY)" rule (`ApplicationAssociator` / `aws_servicecatalogappregistry_alpha`) with **"AWS Resource Groups (MANDATORY)"** using the **stable** `aws_cdk.aws_resourcegroups.CfnGroup` (`AWS::ResourceGroups::Group`), tag-based on the existing `project=<name>` tag — **no alpha package**.
  - Added a **NON-DESTRUCTIVE migration procedure**: add the Resource Group, remove the `ApplicationAssociator` wiring, optionally drop the now-unused `awsApplication` tag — explicitly preserving Lambda functions, CloudWatch log groups, S3 buckets, and databases (never `cdk destroy`, never empty buckets/log groups/DBs). Deleting the AppRegistry Application removes only the registry entry + associations, not workload resources.
  - Dropped `aws_servicecatalogappregistry_alpha` from the still-alpha note (only `aws_lambda_python_alpha` remains); frontmatter "AppRegistry" → "AWS Resource Groups (tag-based)".
  - `deploy.sh` deep-cleanup + multi-project discovery now key on the `project` tag (was `awsApplication` set by AppRegistry).
- **`skills/cdk-infrastructure-patterns.md`** — added a tag-based `CfnGroup` snippet (the skill previously had no resource-grouping example).
- **`prompts/master-demo.md` + `agents/master-demo.json`** — NEVER list now says "resource grouping (Resource Groups)" instead of "AppRegistry".
- **Kiro version bumps 2.8.0 → 2.10.0** in `README.md`, `steering/AGENTS.md` (frontmatter + features heading), `steering/tech.md`, `steering/kiro-cli-troubleshooting.md`; added feature bullets for **2.9.0** (V3 stability + Entra ID session refresh + compact sub-agent tool cards) and **2.10.0** (Config Hot-Reload — agent/MCP configs reconcile live on save, no restart; `chat.disableInheritingDefaultResources`).

### Note

- AWS Agent Toolkit: no new toolkit change required doc edits this round beyond the AppRegistry deprecation; `aws-mcp-server` (GA) stays as-is.
- Avoid the **Resource Groups – Group Lifecycle Events** feature (also moved to maintenance 2026-06-30); plain tag-based groups are fully supported.

## [0.20.0] - Prefer SSM Parameter Store over Secrets Manager for secrets

### Changed

- **`steering/security-policies.md`** — reversed the secrets default. Was "use AWS Secrets Manager for all secrets"; now **prefer SSM Parameter Store (`SecureString`, KMS-encrypted) by default**, and use **Secrets Manager only when specifically required**: RDS/Aurora/Redshift/DocumentDB managed credentials + rotation, an AWS service that needs a Secrets Manager secret ARN (MSK SASL/SCRAM, Amazon MQ event sources, some Bedrock KB vector stores), automatic rotation, or cross-account sharing. Kept "never plaintext env vars for secrets" and "fetch at runtime + cache (Powertools `parameters`)". Frontmatter description updated to match.
- **`steering/aws-standards.md`** — "No Hardcoded Values" rule aligned: SSM Parameter Store (`SecureString` for secrets) by default; Secrets Manager only when rotation/RDS/service-integration requires it; env vars for non-secret config only.

### Note

- Skill references that mandate Secrets Manager for MSK/Amazon MQ/RDS Data API/AgentCore-managed credentials were intentionally left unchanged — those are exactly the "Secrets Manager is required" exceptions, and most are vendored AWS skills.

## [0.19.0] - Route master to the google-workspace subagent

### Changed

- **`prompts/master.md`** — added `google-workspace` to AVAILABLE SUBAGENTS and a COMMON WORKFLOWS routing line. `agents/master.json` already listed it in `availableAgents`/`trustedAgents`, but the prompt never mentioned it, so master never routed there. The entry notes the subagent's MCP needs a local Google OAuth file at `~/.config/google-drive-mcp/gcp-oauth.keys.json` and instructs the agent to fall back gracefully (not retry) if it isn't set up.
- **`README.md`** — added a "Google Workspace agent (optional, local-only setup)" subsection: most users won't have the OAuth client-secrets file, so that one subagent won't connect until they create it, while every other agent works normally. Documents the setup steps and the expected path.

### Added

- **`.gitignore`** — defensive guard for `gcp-oauth.keys.json` / `**/gcp-oauth.keys.json` (Google OAuth client secret — never commit). The real file lives outside the repo at `~/.config/google-drive-mcp/` and was never tracked.

## [0.18.0] - Refresh referenced library versions to latest (2026-06-23)

Swept the config for stale library/version references and bumped them to the current latest (verified against the npm registry, PyPI, and the Node.js release index on 2026-06-23).

### Changed

- **`skills/package.json.template`** — refreshed all dependency pins to latest: React 18→**19.2.7** (+ `@types/react`/`@types/react-dom` 19), `react-router-dom` 6→**7.18.0**, `zod` 3→**4.4.3**, `@hookform/resolvers` 3→**5.4.0**, `tailwindcss` 3→**4.3.1** (+ added `@tailwindcss/postcss`), `tailwind-merge` 2→**3.6.0**, `vite` 5→**8.1.0**, `@vitejs/plugin-react` 4→**6.0.3**, `typescript` 5→**6.0.3**, `vitest`/`@vitest/coverage-v8` 2→**4.1.9**, `jsdom` 25→**29.1.1**, `eslint` 9→**10.5.0**, `eslint-plugin-react-hooks` 5→**7.1.1**, `eslint-config-prettier` 9→**10.1.8**, `@playwright/test`→**1.61.1**, `juice` 11→**12.1.1**, plus minor bumps to TanStack Query, Zustand, RHF, Amplify, prettier, axe, monocart, typescript-eslint. `engines.node` `>=20` → **`>=24`** (latest LTS); `@types/node` aligned to **^24**.
  - **Removed `premailer`** from npm devDependencies — it is not a published npm package (`npm view premailer` is empty; Premailer is a Ruby/Python tool). `juice` is the Node CSS inliner and remains.
  - Added a comment caveat flagging the MAJOR upgrades (React 19, React Router 7, Zod 4, Tailwind 4, Vite 8, TypeScript 6, ESLint 10, Vitest 4) as breaking-change migrations.
- **`steering/tech.md`** — "React 18+" → "React 19+" (frontmatter + Frontend list), matching `prompts/frontend.md` which already specified React 19+.
- **`skills/react-frontend-patterns.md`** — frontmatter "React 18+" → "React 19+".
- **`README.md`** — prerequisite "Node.js 20+" → "Node.js 24+" (latest LTS).
- **`skills/cognito-email-migration.md`** — pinned `boto3==1.35.0` → **`boto3==1.43.36`** (latest).

### Left intentionally unchanged

- **Python 3.14 / `Runtime.PYTHON_3_14`** — already the current stable Python (3.15 not yet released); no change.
- **boto3 minimum-floor statements** (`≥ 1.34.x` in `skills/amazon-bedrock/SKILL.md` and `boto3>=1.34.0` in the Converse SDK reference) — these document the minimum version where the Converse API appeared; raising the floor would make the explanation factually wrong.
- **AWS-fact runtime references** (Lambda "Python 3.12+/Java 11+/.NET 8+", CloudWatch Synthetics runtime versions, a "Python 3.9" timeout example) and **historical CHANGELOG entries** — factual/records, not our version choices.
- **CDK 2.260** — already verified/bumped in v0.17.0.

## [0.17.0] - 2026 ecosystem alignment (CLI V3 readiness, AgentCore GA, Strands 1.0)

Validated the config against recent releases (Kiro CLI 2.8.0/V3, AgentCore harness GA, Strands 1.0, Agent Toolkit for AWS GA, CDK 2.260) and implemented items 1–7, 9, 10 from that review (item 8 skipped per owner).

### Added

- **`steering/AGENTS.md` — "Kiro CLI V3 (Early Access) — Readiness"** section: breaking-changes table (permissions, hooks, agent config, `aws_tool`/supervised-mode removal, sessions, platforms), stay-on-2.x policy, and a `settings/permissions.yaml` note (machine-local, gitignored permanently per V3 docs).
- **`steering/kiro-cli-v3-migration.md`** (new, `inclusion: manual`): full v2→v3 mapping — agent JSON→Markdown+tags, embedded hooks→standalone `.kiro/hooks/*.json` (trigger name table), `toolsSettings`→`permissions`, `kiro-cli agent migrate`, and a migration checklist.
- **`agents/v3-preview/master.md` + `README.md`** (new): draft V3 Markdown translation of `master` (not loaded by 2.x) demonstrating tags, inline `mcpServers`, and a `permissions:` block.
- **`skills/AWS-TOOLKIT-SKILLS-AUDIT.md`** (new): marks 15 vendored awslabs skills as trim candidates (retrievable on demand via the GA AWS MCP Server's `aws___retrieve_skill`/Agent SOPs), keeps `amazon-bedrock` (locally extended) + all custom skills. No deletion (destructive — needs sign-off).

### Changed

- **`prompts/ai-builder.md`** — Default Stack now documents the **AgentCore managed harness GA (Jun 17, 2026)** (Runtime/Memory/Gateway/Identity/Observability + AgentCore CLI + Guardrails-in-Policy) and **Strands 1.0** (Agents-as-Tools/Swarm/Graph/Workflow, A2A, context management, Strands Shell, Evals 1.0); enforced-patterns updated to match.
- **`skills/amazon-bedrock/SKILL.md`** — added an AgentCore managed-harness GA note above the AgentCore Services table.
- **Version bumps to 2.8.0** (+ V3 early-access note) in `README.md`, `steering/AGENTS.md` (frontmatter + features heading + new 2.8.0 bullet), `steering/tech.md`, `steering/kiro-cli-troubleshooting.md`.
- **`steering/aws-standards.md`** — CDK alpha-module note bumped to **2.260** (verified 2026-06-23: `aws-lambda-python-alpha` and `aws-servicecatalogappregistry-alpha` both still alpha at `2.260.0a0`/Beta).
- **`.gitignore`** — `settings/permissions.yaml` note corrected to "gitignored permanently" with the V3 rationale (user/workspace permission rules are machine-local, outside the repo by design).

## [0.16.0] - Image generation reachable from master + region fix

### Fixed

- **`master` could not generate images.** The master agent had no image-generation MCP server of its own — its only path to images was delegating to the `image-gen` subagent, so a direct request found no tool. Added `bedrock-image-mcp-server` to `agents/master.json` `mcpServers` (loads on demand via Tool Search), giving master first-class image tools (`generate_image`, `generate_image_sd35`, `remove_background`, upscaling/inpaint/outpaint, etc.) while `image-gen` remains for larger multi-asset workflows.
- **Missing `AWS_REGION` on every Bedrock image server.** Added `"AWS_REGION": "us-east-1"` to the `bedrock-image-mcp-server` env in `agents/image-gen.json`, `frontend.json`, `web-builder.json`, and `ai-builder.json` (and the new master entry). Amazon Bedrock Runtime requires an explicit region; the AWS-published config for this package specifies it.

### Changed

- **`prompts/master.md`** — "Generate images" workflow now documents using the `bedrock-image-mcp-server` tools directly for one-off assets and delegating to `image-gen` for batches/icon sets/Frame-TV art.
- **`agents/master.json`** — welcome message now mentions image generation.
- **`README.md`** — Bedrock Image MCP table row updated to `master, image-gen, frontend, web-builder, ai-builder` (was a stale `frontend, web-builder, image-gen + 3`).

### Verified

- Confirmed `bedrock-image-mcp-server` is the AWS-recommended successor to the now-**deprecated** `awslabs.nova-canvas-mcp-server` (the deprecation notice on PyPI explicitly redirects to this package).
- Live MCP stdio handshake against `bedrock-image-mcp-server@latest` returned 20 tools (`generate_image`, `generate_image_with_colors`, `generate_image_sd35`, `transform_image_sd35`, `upscale_creative/conservative/fast`, `inpaint_image`, `outpaint_image`, `search_and_replace`, `search_and_recolor`, `remove_object`, `remove_background`, `sketch_to_image`, `structure_control`, `style_guide`, `style_transfer`, mask helpers).
- `./validate.sh` → all 20 agents validate, JSON parses, "Safe to push."

## [0.15.0] - Per-project CHANGES.md logging rule

### Added

- **`steering/change-logging.md`** (new `inclusion: always` steering doc) — mandates that every project maintain a `CHANGES.md` at its root. After any set of file changes, before returning to the user, the agent appends a round-numbered, timestamped entry (`## Round N — <YYYY-MM-DD HH:MM:SS ±HH:MM>` header + bullet list). Specifies round-number monotonicity, GitHub-friendly formatting, first-time file scaffold, bottom-append ordering, and what counts as a change-set. Applies to ALL agents, subagents, and sessions in ANY project.
  - Clarifies it is distinct from a release-oriented `CHANGELOG.md` (a project may keep both) and that the `CHANGES.md` write happens before the `post-task-recommendations.md` "Recommended Next Steps" section.

### Changed

- **`README.md`** — bumped always-loaded steering doc count 16 → 17 (intro line + "Steering Docs" section header); added "change logging" to the steering topics list.

## [0.14.1] - Model effort note (C/5)

### Added

- **`steering/tech.md` "Kiro CLI Tooling"** — two bullets documenting model reasoning effort:
  - `/effort` levels (low / medium / high / xhigh / max) + the `--effort` launch flag; lower = faster/cheaper, higher = more reasoning
  - Model + effort preferences persist automatically across sessions (CLI 2.6.0+) — no `set-current-as-default` step needed

### Note

- C/6 (`/goal` + queue steering) was already covered by the v0.14.0 "Features Worth Knowing (through 2.7.0)" list in `steering/AGENTS.md` — no dedicated subsection added, to keep the always-loaded doc lean.

## [0.14.0] - Kiro CLI 2.7.0 alignment

### Added

- **`steering/AGENTS.md` — Subagent Review Loops** (Kiro CLI 2.5.0+ capability). Documented native reviewer→implementer loops: a reviewer stage emits a trigger phrase (e.g., `NEEDS_CHANGES`) that loops work back to the implementer with feedback as context, bounded by `max_iterations`, all before results return to the parent. New "Subagent Review Loops" section + a Delegation Rules bullet. Good fits called out: code review (`serverless`/`frontend` → `security`/`testing`), refactor, docs accuracy (`docs` → `research`).
- **`steering/AGENTS.md` — refreshed "Kiro CLI Features Worth Knowing (through 2.7.0)"** (was "2.3.0 Features"). Each feature now annotated with the version it shipped in: side channels / OAuth clientId / `KIRO_HOME` / TUI keybindings (2.3.0), `/rewind` (2.4.0, enriched 2.7.0), model reasoning effort `/effort` + `--effort` (2.4.0/2.6.0), subagent review loops + thinking display (2.5.0), transcript export + persistent model/effort prefs (2.6.0), `/goal` + queue steering (2.7.0).

### Changed

- Version references bumped from 2.3/2.4 era to 2.7.0:
  - `README.md` — "latest tested with 2.4.1" → "2.7.0"
  - `steering/AGENTS.md` frontmatter — "Kiro CLI 2.3.0+ features" → "2.7.0+", added "subagent review loops" keyword
  - `steering/tech.md` — frontmatter + "Kiro CLI Tooling" line "2.3.0+" → "2.7.0+"

### Reviewed, no change needed

- **MCP servers** — nothing in CLI 2.4–2.7 changes the MCP system in a way that affects our stack (the only MCP change, OAuth `clientId` for HTTP servers, was 2.3.0 and we're all stdio)
- **Models** — unchanged since May 28; `claude-opus-4.8` default stands
- **Agent JSON configs + `settings/cli.json`** — no functional changes required; `chat.enableThinking: true` already covers the default-on thinking display
- **General changelog** (Pro Max tier, HIPAA, GovCloud, student plan) — not config-relevant

## [0.13.2] - master-demo prompt rewrite (tighter, no time budget)

### Changed

- **`prompts/master-demo.md` rewritten** — condensed from ~124 lines to a tighter, scannable prompt. Substantive improvements:
  - "Deploy FIRST, validate AFTER" — skip `cdk synth` / local pre-deploy checks; the deploy + post-deploy live sweep are the only validation
  - Minimal `cdk.json` (`{"app": "python3 app.py"}`, no feature-flag block), unpinned `requirements.txt` (no install-then-introspect)
  - `deploy.sh` must be **bash-3.2-safe** (macOS default — no empty-array `[@]` expansion under `set -u`)
  - "Lambdalith" single-file Lambda, latest Python runtime, stdlib `logging`
  - CORS guidance clarified: configure on `HttpApi` via `cors_preflight`; do NOT set `Access-Control-*` headers in the Lambda (gateway adds them — avoids duplicates)
  - Consolidated NEVER list into one dense line
  - Tighter 5-step FLOW (plan → write all files → deploy → sweep → report URL)
  - **No time budget** — qualitative "Speed is the priority" framing kept, but the `~7 minutes` numeric target was removed to stay consistent with the v0.11.1 "remove all time budgets" decision and the v0.13.1 "No Time Estimates" / "Timestamped Output" global rule

### Added

- **`.gitignore`**: `*.bak`, `*.backup`, `* copy.*` patterns — stowaway prevention for editor/manual backup files (caught a stray `prompts/master-demo.md.bak`)

## [0.13.1] - Timestamped output rule

### Added

- **`Timestamped Output (MANDATORY)`** rule in `steering/development-workflow.md` (inclusion: always — applies to every agent, every session). Agents now stamp their output with the current local time so the user can see WHEN each comment, decision, or status update was made.
  - Uses the `Current time:` value from the session context (carries the user's timezone offset)
  - Timestamp at the start of every response + before major status updates in long-running responses (per-phase, before/after long tool runs, when reporting results)
  - Compact format: `[HH:MM:SS TZ]` or `[YYYY-MM-DD HH:MM:SS -06:00]`, always with the timezone offset/abbreviation
  - Applies to feedback, reasoning narration, progress updates, and final summaries
  - **Explicitly distinguished from the "No Time Estimates" ban** — a wall-clock timestamp of when a comment was written is NOT a prediction of how long work will take. Printing the current time is encouraged; predicting durations stays banned.
  - If the turn's context has no current time, omit the timestamp rather than fabricate one
- Added "timestamped output" to the doc's frontmatter `description` for discoverability

## [0.13.0] - Demo agent consolidation (one master-demo)

### Removed

- **Orchestrator `master-demo` agent deleted** — `agents/master-demo.json` (the parallel-subagent-showcase version) and its `prompts/master-demo.md`. The two-demo-agent split (orchestrator + single) added complexity without enough payoff; one demo agent is cleaner.

### Changed

- **`master-demo-single` renamed → `master-demo`** (via `git mv`, history preserved). The surviving demo agent is the lean single-agent version: no subagents, only `aws-mcp-server` (Agent Toolkit for AWS) + the `aws-serverless` skill bundle.
  - `agents/master-demo-single.json` → `agents/master-demo.json`
  - `prompts/master-demo-single.md` → `prompts/master-demo.md`
  - Agent `name`: `master-demo-single` → `master-demo`
  - `prompt` URI updated to `file://~/.kiro/prompts/master-demo.md`
  - `description` reworded (dropped "lean variant of master-demo" framing — there's no longer a master-demo to be a variant of)
  - `welcomeMessage` updated to "master-demo ready…"
  - Keyboard shortcut: inherits **`shift+m`** (the mnemonic shortcut freed by deleting the old orchestrator). `ctrl+7` is now free.
  - Prompt self-references updated; the "switch to master-demo for parallel work" fallback now points to the `master` orchestrator (the only orchestrator that fans out to subagents)
- **README**: collapsed the two demo-agent rows into one `master-demo` row; agent count 16 → 15; AWS MCP "All 16 agents" → "All 15 agents"
- **`steering/AGENTS.md`**: collapsed the two "When to Use Which Agent" demo lines into one
- **`steering/aws-standards.md`**: `-y` flag note reworded from "demo orchestrator (`master-demo`)" to just "`master-demo` agent" (it's no longer an orchestrator)

### Counts after consolidation

- **Agents**: 15 shareable (was 16), 20 total on disk (was 21)
- No keyboard shortcut conflicts; `ctrl+7` freed

### Why

The orchestrator demo and single-agent demo had identical hard rules (no UI/WAF/Route53/AppRegistry/Powertools/X-Ray/cdk-nag/Kiro-Specs, always CORS, OpenAPI 3 native) — the only difference was subagent fan-out. Maintaining two near-identical prompts was redundant. The single-agent version is the better default for live demos (one linear thread the audience can follow), and anyone needing parallel orchestration can use the full `master` agent.

## [0.12.3] - apigatewayv2-alpha → stable migration + CDK alpha-module rule

### Changed

- **`prompts/master-demo.md` + `prompts/master-demo-single.md`** — migrated the HTTP API efficiency rule from the deprecated `aws_apigatewayv2_alpha` to stable `aws_cdk.aws_apigatewayv2` (in `aws-cdk-lib`). The `aws-cdk.aws-apigatewayv2-alpha` PyPI package was retired in Dec 2023 (Development Status: Inactive, last release 2.114.1a0) and all constructs graduated to `aws-cdk-lib`. Updated 3 references total:
  - HTTP API construct: `aws_apigatewayv2_alpha.HttpApi` → `aws_cdk.aws_apigatewayv2.HttpApi` (`from aws_cdk import aws_apigatewayv2 as apigwv2`)
  - CORS config: `aws_apigatewayv2_alpha.CorsPreflightOptions` → `apigwv2.CorsPreflightOptions`
  - Added explicit "do NOT use the deprecated alpha package" warnings + pointer to `aws_cdk.aws_apigatewayv2_integrations` for Lambda integrations
- **`steering/AGENTS.md`** — trimmed the verbose "Use when the demo benefits from one continuous thread of work…" clause from the `master-demo-single` routing line (the master-demo vs master-demo-single comparison was removed from the prompt itself; this keeps the docs consistent).
- **`prompts/master-demo-single.md`** — removed the "WHEN TO USE master-demo-single vs master-demo" comparison block (the routing guidance lives in AGENTS.md / README, not in the agent's own prompt).
- **`settings/cli.json`** — restored the trailing newline (matches `.editorconfig` `insert_final_newline = true`).

### Added

- **`steering/aws-standards.md`** — new "CDK Alpha Modules (MANDATORY)" rule under CDK Infrastructure:
  - Always prefer the stable `aws-cdk-lib` module when one exists; verify via `aws___search_documentation` or the module's PyPI page before relying on any `*_alpha` package
  - **Known graduations** (use stable, not alpha): the `aws-cdk.aws-apigatewayv2-alpha` trio → `aws_cdk.aws_apigatewayv2` + `aws_cdk.aws_apigatewayv2_integrations` + `aws_cdk.aws_apigatewayv2_authorizers`
  - **Still alpha** (re-check before use): `aws_lambda_python_alpha` (`PythonFunction`), `aws_servicecatalogappregistry_alpha` (`ApplicationAssociator`)

### Why

A user audit flagged that the demo prompts still referenced `aws-cdk.aws-apigatewayv2-alpha`, which has been deprecated since Dec 2023. Confirmed via PyPI (Development Status: 7 - Inactive) and the current CDK docs (2.252.0) that all three apigatewayv2 submodules now live in `aws-cdk-lib`. Added a general alpha-module rule so future agents check graduation status before pinning any `*_alpha` package.

## [0.12.2] - Playwright migration polish: tooling, regression guard, more templates

### Added

- **README "Local Tooling Required by MCP Servers" table** — new row for **Playwright browsers**: `npx playwright install --with-deps chromium firefox webkit`. Used by the `@playwright/mcp` server on `frontend`, `testing`, and `web-builder` agents. Without this, the MCP starts but every browser-launch action fails.
- **`validate.sh` Step 6: Cypress regression guard** — defensive check that scans every tracked file for `cypress` or `data-cy` references. Allow-list: `CHANGELOG.md` (historical) and `skills/cypress-to-playwright-migration.md` (intentional examples showing what to migrate FROM). If a regression slips through (e.g., someone copies an old test file into the repo), the guard surfaces it with the file paths and a pointer to the migration runbook.
- **`skills/package.json.template`** (111 lines) — copy-paste-ready starter `package.json` for React + Playwright projects deployed via this config. Includes Vite + React 18 + TypeScript, Vitest + RTL for unit tests, Playwright + `@axe-core/playwright` + `monocart-coverage-reports` for E2E with coverage, ESLint flat config, Tailwind CSS, react-hook-form + zod, TanStack Query + Zustand, Premailer/Juice for the email build pipeline. All version pins are placeholders — projects should `npm install <pkg>@latest` per the daily-upgrade rule.
- **`skills/playwright-fixtures.template.ts`** (181 lines) — copy-paste-ready Playwright fixtures file demonstrating the Cypress-custom-commands → Playwright-fixtures migration pattern. Includes:
  - Page Object classes (`DashboardPage`, `InvoicePage`) with constructor-based dependency injection
  - `TestData` factory using `APIRequestContext` for seeding via the API (replaces `cy.fixture` patterns)
  - `MockedApi` helpers (`stubCreateInvoice`, `stubListInvoices`, `stubFailure`) wrapping `page.route()` (replaces scattered `cy.intercept` calls)
  - Sample spec showing how to consume the fixtures in tests

### Verified (no fixes needed)

- `master-demo` and `master-demo-single` NEVER lists already explicitly mention "No Playwright tests" (added in v0.12.0 migration commit). No change required.
- `cy.session()`, `cy.intercept()`, `cy.visit()`, `cy.get()` references in tracked files: all 16 occurrences are intentional and correctly placed inside `skills/cypress-to-playwright-migration.md` (showing what to migrate FROM) or in the CHANGELOG describing the migration table. The new validate.sh Step 6 explicitly allow-lists both files.

### Why

The previous v0.12.0 + v0.12.1 commits completed the Cypress → Playwright migration but left three small gaps that this commit closes:

1. **Local tooling discoverability** — a new contributor cloning the repo might not realize `@playwright/mcp` needs browser binaries installed via a separate command. README table now makes it explicit.
2. **Regression defense** — without an automated check, future contributors could accidentally re-introduce `data-cy` selectors or `cy.*` calls. validate.sh Step 6 makes this loud.
3. **Starter completeness** — projects starting from this config now have copy-paste templates for `playwright.config.ts`, `auth.setup.ts`, `package.json`, AND fixtures pattern. No need to assemble these from memory.

## [0.12.1] - Playwright migration polish

### Added

- **`skills/playwright-config.template.ts`** (113 lines) — copy-paste-ready `playwright.config.ts` matching the v0.12.0 standards: `data-testid` selectors, `storageState` programmatic auth, `fullyParallel`, `retries` on CI, `baseURL` from env, V8 trace + screenshot + video on failure, separate `setup` project for auth, 5 browser projects (chromium / firefox / webkit / mobile-chrome / mobile-safari at the standard breakpoints), `webServer` for local dev.
- **`skills/playwright-auth-setup.template.ts`** (113 lines) — copy-paste-ready `tests/e2e/auth.setup.ts`. Two auth flow examples (Cognito InitiateAuth REST and custom backend `POST /api/auth/login`), localStorage / cookie persistence into `playwright/.auth/user.json`, dashboard verification, secrets from `process.env`. Documents the anti-patterns it avoids (UI login, hard-coded creds).
- **`skills/cypress-to-playwright-migration.md`** (334 lines) — step-by-step runbook for projects with existing Cypress test suites. Covers: install/uninstall, directory structure, `data-cy` → `data-testid` bulk rename, mechanical test transformations table (`cy.get` → `getByTestId`, `cy.intercept` → `page.route`, `cy.session` → `storageState`, `cy.wait('@alias')` → `page.waitForResponse`, etc.), Page Object migration, custom commands → Playwright fixtures, side-by-side run validation before deletion, `.gitignore` / `package.json` / CI updates, accessibility test migration, common gotchas, partial-migration rollback strategy.
- **`prompts/web-builder.md`** — new "PLAYWRIGHT MCP USAGE" paragraph clarifying that web-builder's bundled `@playwright/mcp` is for ad-hoc browser inspection during scaffolding (verifying CloudFront deployments came up, checking shadcn components render, generating selectors via `generate_locator`). Test SUITES still delegate to the `testing` subagent — don't write `tests/e2e/*.spec.ts` directly from web-builder.

### Verified (no fixes needed)

- `master-demo` and `master-demo-single`: confirmed NO browser MCPs in their configs (correct — they explicitly forbid all browser testing). MCP list: `master-demo` has 5 (web-search/context7/github/sequentialthinking/aws-mcp-server), `master-demo-single` has 1 (aws-mcp-server only).
- `kiro-cli mcp list`: `testing` agent loads `playwright` MCP successfully (alongside aws-mcp-server, chrome-devtools, context7). `web-builder` loads `playwright` alongside its 7 other MCP servers.
- `steering/aws-standards.md`: zero E2E references (correct — it's CDK/Lambda focused, E2E rules live in `development-workflow.md`).
- README already has a `[Releases](https://github.com/seandkendall/kiro-config/releases)` link near the top (item 10 from the previous turn's recommendations was effectively done).

### Changed

- README: Skills 26 → 27, Custom (10) → Custom (11) with "Cypress-to-Playwright migration" added to the list.

## [0.12.0] - Cypress → Playwright migration

Full migration from Cypress to Playwright across the entire config. Decisions confirmed with user:

- `data-cy` → `data-testid` everywhere (Playwright-native convention)
- MCP only (no separate `@playwright/cli` skill)
- `@playwright/mcp@latest` (matches the daily-upgrade-deps rule)
- E2E expertise folded into the `testing` agent — dedicated `cypress` subagent deleted
- `@axe-core/playwright` library imports inside specs for accessibility (no separate a11y MCP)

### Removed

- **`agents/cypress.json` deleted** — E2E expertise moved into the `testing` agent
- **`prompts/cypress.md` deleted**
- **`@jprealini/cypress-mcp`** dropped from agent configs
- **`@browsermcp/mcp`** dropped from `testing` agent (replaced by `@playwright/mcp`)
- All `data-cy` selector references across steering / skills / README

### Added

- **`@playwright/mcp@latest`** added to `testing` agent with flags `--headless --isolated --caps=testing,storage,devtools` (Microsoft official Playwright MCP, 4.8M weekly downloads, 33.3k stars, no API key needed)
- **`@playwright/mcp@latest`** added to `web-builder` agent with `--headless --isolated`
- New "Playwright E2E Standards" section in `steering/development-workflow.md` covering: `data-testid` selectors via `page.getByTestId()`, `storageState` programmatic auth, `expect.poll()` and `page.waitForResponse()` waits (never `page.waitForTimeout`), `playwright.config.ts` baseURL + fullyParallel, `playwright-coverage` / `monocart-coverage-reports` for coverage, `@axe-core/playwright` for a11y, `--isolated` flag for parallel MCP browser sessions
- "Playwright E2E Issues" section in `steering/troubleshooting.md` with concrete recipes: `storageState` not loading, flake on CI, `page.route()` not matching, replacing `page.waitForTimeout`

### Changed

- **`testing` agent prompt** — owns ALL E2E work via Playwright. Drops the previous "delegate Cypress E2E to cypress subagent" delegation language.
- **`master.json` welcomeMessage** — "14 specialists" → "13 specialists" (cypress removed)
- **`master.json` / `ai-builder.json` / `web-builder.json` subagent rosters** — `cypress` removed from `availableAgents` and `trustedAgents`
- **`prompts/master.md`** — subagent list, parallel-chain workflow example, "Build me an app" workflow, "Write E2E tests" workflow all updated
- **`prompts/web-builder.md`, `ai-builder.md`, `reinvent.md`, `shopify.md`, `frontend.md`** — delegation paragraphs scrubbed of cypress, replaced with `testing` for E2E
- **`prompts/master-demo.md`, `master-demo-single.md`** — NEVER lists scrubbed of "Cypress" name; rules unchanged (still forbid all browser testing)
- **`prompts/accounting.md`** (local-only) — same treatment for consistency
- **`skills/testing-patterns.md`** — Cypress Quick Reference → Playwright Quick Reference (`page.getByTestId()`, `tests/e2e/*.spec.ts`, `tests/e2e/pages/*.ts`)
- **`skills/react-frontend-patterns.md`** — full `data-cy Selectors (MANDATORY — for Cypress)` section rewritten as `data-testid Selectors (MANDATORY — for Playwright)`. Naming pattern, table, rules, and code-review-enforcement language all updated.
- **`skills/gitignore.template`** — `cypress/screenshots/`, `cypress/videos/`, `cypress/downloads/` replaced with `test-results/`, `playwright-report/`, `playwright/.cache/`
- **`skills/mcp-tool-discovery.md`** — Cypress selector example → Playwright `generate_locator` MCP tool
- **`skills/deploy-on-aws.md`** — Pre-deployment quality gate: "Cypress E2E (target 100%)" → "Playwright E2E (target 100%)"
- **`steering/structure.md`** — directory layout `cypress/{e2e,pages,support,fixtures}/*.cy.ts` → `tests/e2e/{pages,fixtures}/*.spec.ts`
- **`steering/accessibility-standards.md`** — "Test in Cypress E2E" → "Test in Playwright E2E"
- **`steering/post-task-recommendations.md`** — Testing gaps recommendation updated
- **`steering/AGENTS.md`** — testing row updated, cypress row deleted from subagent table
- **`steering/tech.md`** — Testing tools list: Cypress (E2E) → Playwright (E2E with data-testid selectors)
- **README.md** — cypress row deleted from agent table, testing description updated, agent count 17 → 16, AWS MCP "All 17 agents" → "All 16"

### Counts after migration

- **Agents**: 16 (was 17)
- **Master subagent roster**: 13 (was 14)
- **Web-builder subagent roster**: 10 (was 11)
- **AI-builder subagent roster**: 9 (was 10)
- **Cypress references in non-CHANGELOG tracked files**: 0 (verified via grep)
- **`data-cy` references in tracked files**: 0 (verified via grep)

### Why

Microsoft's `@playwright/mcp` is the canonical browser-automation MCP in 2026 and is maintained by the Playwright core team. The official toolkit covers everything we used Cypress for plus capabilities Cypress doesn't have (multiple browsers including webkit/firefox, Playwright tracing, video recording, accessibility-tree-based interaction, request route mocking, `storageState` auth). The `cypress` subagent was a single-framework specialist; folding E2E into `testing` reduces agent count and makes the migration future-proof.

## [0.11.6] - Settings drift defenses + security email templates

### Added

- **`steering/development-workflow.md`** — two new MANDATORY rules:
  - **Settings Change Confirmation** — when `git add -A` would sweep up a `settings/cli.json` (or `agents/*.json`) change Kiro CLI silently mutated, surface the diff in your response BEFORE committing and ask the user. Never auto-revert. The user may have intentionally changed the setting outside this session.
  - **Stage Specific Files** — for narrow-scope changes, prefer `git add <files>` over `git add -A`. Three real stowaways have been caught in this project's history (`settings/survey_state.json`, two `chat.greeting.enabled` flips). Defensive default is to stage only what was intentionally changed.
- **`validate.sh` Step 5: Settings drift check** — soft warning (doesn't block) when `settings/cli.json` or `agents/*.json` has uncommitted changes. Surfaces the diff with revert instructions and a reminder to use `git add <specific-file>`.
- **`skills/email-templates/login-new-device.html`** + **`.txt`** (123 + 21 lines) — informational email when a user signs in from a new device or location. Sign-in details box (device / approximate location / time / IP), single CTA "This wasn't me" that links to the lock-account flow.
- **`skills/email-templates/security-alert.html`** + **`.txt`** (153 + 30 lines) — urgent email for the Cognito `AccountTakeOverNotification` trigger source OR when your own risk engine flags suspicious activity (impossible-travel velocity, brute-force, credential stuffing). Red banner, hard-coded warning color (NOT brand color — never green/blue for alerts), prominent "Lock my account" CTA, numbered recovery steps.
- **`README.md`** Configuration section — `chat.greeting.enabled: true` added to the documented defaults so setup is reproducible across machines.

### Changed

- **`chat.greeting.enabled = true`** is now the intentional default (previous session had it as false; user confirmed they want it on).

### Decisions documented

- **Master-demo greeting propagation skipped.** `chat.greeting.enabled` is a CLI-global setting in `settings/cli.json`, not a per-agent setting. Every agent (master, master-demo, master-demo-single, etc.) inherits the global value. No per-agent override is needed or possible.

## [0.11.5] - Email starter templates + Cognito migration runbook

### Added

- **`skills/email-templates/verification.html`** (106 lines) — brand-matched verification code email with prominent monospace code display. Used for Cognito SignUp / ResendCode / VerifyUserAttribute / UpdateUserAttribute trigger sources.
- **`skills/email-templates/password-reset.html`** (117 lines) — brand-matched password reset email with code display + CTA button to the reset page. Used for Cognito ForgotPassword.
- **`skills/email-templates/{welcome,verification,password-reset}.txt`** — plain-text companions for the three HTML templates. Hand-authored for readable plain-text rendering (not auto-converted from HTML).
- **`skills/cognito-email-migration.md`** (220 lines, `inclusion: auto`) — runbook for migrating an existing Cognito User Pool from default emails to a CustomEmailSender Lambda. Covers pre-flight, important caveat (one-way door — no fallback to default Cognito if Lambda fails), 8 migration steps, end-to-end test matrix, monitoring (CloudWatch errors, DLQ depth, SES bounce rate, synthetic test pass rate), and rollback plan.
- **`CONTRIBUTING.md`** — new "Email Templates" section. Contributors must follow `email-standards.md`, run new templates through the 20-item Email Checklist, place templates under `skills/email-templates/` with `.txt` companion, use the build pipeline (Premailer / Juice), and follow the migration runbook for existing User Pools.

### Verified

- AST compile check on `skills/email-templates/cognito-email-handler.py` — parses cleanly (210 lines, 7952 bytes)
- Audit: no agents currently load `skills/email-templates/*` as upfront resources. By design — templates are read-on-demand when relevant, not preloaded into every agent's context. The steering doc and rendering skill auto-include via keyword match.

### Decisions documented

- **`email-standards.md` stays as steering doc, NOT converted to a skill.** Considered moving to `skills/` for opt-in loading via `aws___retrieve_skill`, but kept as steering because: (a) the "always custom HTML, never defaults" rule is mandatory, not advisory; (b) agents won't think to retrieve a skill called "email-standards" — they'll assume they know how to send an email; (c) auto-trigger on keywords (signup, verification, password reset, Cognito email, SES, welcome, magic link) is the right behavior. Skills are for opt-in domain expertise; steering is for hard rules. Email defaults are a hard rule.

## [0.11.4] - Email standards: samples, render skill, checklist, decisions

### Added

- **`skills/email-templates/welcome.html`** (126 lines) — copy-paste-ready brand-matched welcome email template. Inline-styles-friendly source, `<table>` layout, preheader, single primary CTA, footer with mailing address + preferences link, dark-mode-safe. Placeholders: `{{ product_name }}`, `{{ logo_url }}`, `{{ primary_color }}`, `{{ accent_color }}`, `{{ user_name }}`, `{{ cta_url }}`, `{{ company_address }}`, `{{ unsubscribe_url }}`, `{{ support_email }}`.
- **`skills/email-templates/cognito-email-handler.py`** (210 lines) — sample Cognito `CustomEmailSender` Lambda. KMS-decrypts the verification code via the AWS Encryption SDK, renders Jinja2 templates, sends via SES with both HTML + plain-text parts (`multipart/alternative`). Maps all 7 Cognito trigger sources (SignUp, ResendCode, ForgotPassword, UpdateUserAttribute, VerifyUserAttribute, AdminCreateUser, AccountTakeOverNotification) to the right template + subject. Includes the CDK wiring as a reference comment block.
- **`skills/email-template-rendering.md`** (196 lines) — companion skill covering the build pipeline: Premailer (Python) and Juice (Node) for CSS inlining, plain-text fallback authoring, local preview workflow, cross-client testing options (Litmus / Email on Acid / Mailtrap), anti-patterns. Wires into `deploy.sh` as a pre-deploy step.
- **Email Checklist (20 items)** added to `steering/email-standards.md` — runs through every requirement before go-live: no defaults, no emojis, brand match, subject under 50 chars, preheader, single CTA, touch targets, inline CSS, plain-text alternative, web-safe fonts, alt text, color contrast, physical address, unsubscribe link, From-domain verified, cross-client preview, dark-mode, no `<script>`, subject+preheader read sensibly, real test send.
- **Templating Engines Comparison table** added to `steering/email-standards.md` — Jinja2 / Mustache / MJML / SES TemplateData with decision rules: Cognito-driven emails → Jinja2 in CustomEmailSender Lambda; app-driven transactional → Jinja2 OR pre-registered SES `CfnTemplate`; marketing → MJML compiled at build time.

### Audit results (no fixes needed)

- `prompts/` — zero references to "default Cognito email", Hosted UI defaults, or default SES templates
- `skills/amazon-bedrock/`, `skills/aws-serverless/` — no email-related guidance that conflicts with the new standards
- All existing agents will pick up the new rules through the auto-included `email-standards.md`

### Decisions documented

- **`inclusion: auto` retained** for `email-standards.md` (NOT switched to `always`). Most sessions never touch email — frontend component work, infrastructure tweaks, debugging. Loading 158 lines into every session is context bloat. The rich keyword list (email, verification, password reset, Cognito email, SES, welcome, magic link, etc.) reliably triggers when email work actually comes up.
- **No dedicated `email-builder` subagent.** Adding a 23rd agent for email construction would over-fragment the roster. Email work always comes up inside a broader build (Cognito flow → `serverless`, marketing flow → `web-builder`, AI notification → `ai-builder`). The steering doc + sample template + Lambda handler + render skill already give those agents everything they need.

## [0.11.3] - Email standards

### Added

- **`steering/email-standards.md`** (158 lines, `inclusion: auto`) — every user-facing transactional email this system sends MUST be a custom, brand-matched HTML email. No defaults, no emojis, full color, mobile-responsive, with plain-text fallback.
  - **Banned**: default Cognito verification email, default SES Welcome template, default Amplify Auth emails, plain-text-only when HTML is appropriate, emojis (subject line / preview / body), generic third-party templates without brand customization, external stylesheets (most clients strip `<link>`/`<style>`)
  - **Required visual**: brand match (logo / palette / typography / voice), full color, mobile single-column max-600px, inline CSS, touch-target buttons (44x44 min), one primary CTA per email
  - **Required technical**: `multipart/alternative` (HTML + plain text), web-safe fonts, absolute image URLs with `alt` text, no background images (Outlook strips them), cross-client rendering tests (Gmail / Outlook / Apple Mail / dark mode)
  - **Compliance**: physical mailing address footer (CAN-SPAM / CASL), unsubscribe / preferences link, From-domain verification (SPF + DKIM + DMARC)
  - **AWS implementation**: Cognito `CustomEmailSender` Lambda trigger with KMS-decrypted code; SES `CfnTemplate` for non-Cognito emails (welcome, billing, notifications)
  - **File layout**: `emails/{welcome,verification,password-reset,login-new-device}.{html,txt}` + `partials/header.html` + `partials/footer.html` + `styles.css` (inlined at build)
  - **Cross-references**: `accessibility-standards.md` (WCAG color contrast), `aws-standards.md` (Cognito custom UI rule), `security-policies.md` (SES API key management)
- **`steering/aws-standards.md`** Cognito section — new "Custom Cognito Emails (MANDATORY)" sub-rule that bans default Cognito verification, password-reset, and MFA emails. Points to `email-standards.md` for the full rule.

### Why

The base steering already mandated custom Cognito UI (login, registration, password reset pages) but said nothing about the emails Cognito sends. Default Cognito emails ("Your verification code is XXXXXX" with no styling) ship plain text from `no-reply@verificationemail.com` — that breaks the visual continuity the custom UI works hard to establish. Email is also a touchpoint where most teams default-to-default, so codifying it as a steering rule is high-leverage.

## [0.11.2] - master-demo-single agent

### Added

- **`master-demo-single` agent** — single-agent variant of `master-demo` for demos that benefit from one continuous thread of work rather than parallel orchestration. Same hard scope as `master-demo` (no UI, WAF, Route53/custom domains, AppRegistry, Powertools, X-Ray, cdk-nag, Kiro Specs, CI/CD) but with key simplifications:
  - **No subagents.** This agent does everything itself — write CDK, write Lambda handlers, deploy via `./deploy.sh -y`, verify endpoints + CORS. The whole demo is one linear flow.
  - **Only `aws-mcp-server`** (the AWS Agent Toolkit's core MCP). No `github`, no `web-search`, no `context7`, no `sequentialthinking`. Lean on purpose.
  - **`aws-serverless` skill bundle as primary reference** — covers Lambda configuration, API Gateway debugging, Step Functions, EventBridge, event source mappings, cold starts, deployment with SAM/CDK, troubleshooting.
  - Uses the v0.11.0 `deploy.sh` contract with `-y` for auto-confirm.
  - Keyboard shortcut: `ctrl+7`.
- README agent table updated: 16 → 17 agents
- AWS MCP Server count: "All 16 agents" → "All 17 agents"
- AGENTS.md "When to Use Which Agent" updated with `master-demo-single` and routing guidance ("use when the demo benefits from one continuous thread of work rather than parallel orchestration")

### When to use which demo agent

| Agent                         | Best for                                                                                                 |
| ----------------------------- | -------------------------------------------------------------------------------------------------------- |
| `master-demo` (shift+m)       | Demos showing how subagents fan out in parallel — the orchestration IS the show                          |
| `master-demo-single` (ctrl+7) | Demos where the audience benefits from one focused, linear thread — no orchestration overhead to explain |

Both follow identical hard rules; the only difference is whether subagents are involved.

## [0.11.1] - Time-budget removal + deploy.sh template hardening

### Removed

- **All time budgets from `master-demo`** — the previous "10-MINUTE BUDGET" framing in `prompts/master-demo.md` directly violated the existing **"No Time Estimates (MANDATORY)"** rule in `steering/development-workflow.md`. Renamed `SPEED RULES` → `EFFICIENCY RULES`. Dropped every "10 minutes / 10-minute / under N minutes" reference. The same 9 efficiency tradeoffs (skip Specs, HTTP API, PAY_PER_REQUEST, single stack, no Layers, etc.) are kept — they're concrete tradeoffs, not time estimates.
- Added an explicit `NO TIME ESTIMATES` reminder block in `master-demo.md` cross-referencing `development-workflow.md`. If asked "how long?", respond with scope (number of stacks, services, resources) — never time.
- `master-demo.json` `welcomeMessage` updated: dropped "<10min budget", trimmed to 175 chars.

### Added

- **`skills/gitignore.template`** (96 lines) — copy-paste-ready `.gitignore` for AWS CDK + React projects deployed via `deploy.sh`. Includes `.deploy-state.json` (per-profile state file from the v0.11.0 contract), all `.env*` patterns, AWS credential files, CDK output dirs, Python/Node/Vite caches, Cypress artifacts, editor/OS junk.
- **`ai-builder.md`** — explicit deploy.sh contract reference added to the AgentCore app-build orchestration section. Lists the 5 flags, points to `.deploy-state.json` for per-profile state, references `skills/deploy.sh.template`. (master.md and web-builder.md don't deploy directly — they delegate to `serverless` which inherits the contract from `aws-standards.md`.)

### Changed

- **`master-demo` prompt — explicit `-y` flag usage in deployment flow.** All `./deploy.sh` invocations now show `./deploy.sh -y` (deploy) and `./deploy.sh --delete -y` (teardown), making the demo's auto-confirm pattern explicit.
- **`skills/deploy.sh.template` Route53 cleanup made concrete.** The previous `# TODO: Route53 record cleanup` placeholder is replaced with a working implementation:
  - Walks up the domain levels to find the hosted zone (e.g., `d1.app.example.com` → `app.example.com` → `example.com`)
  - Lists any `RecordSets` whose Name matches the deployed domain (these are orphans `cdk destroy` left behind)
  - Asks the user to confirm before deletion (skipped under `-y`)
  - Builds a Route53 change-batch with `DELETE` actions and submits via `change-resource-record-sets`
  - **Never deletes the hosted zone itself** — zones are treated as shared infra across projects in the account

## [0.11.0] - deploy.sh full contract + Claude Opus 4.8

### Changed

- **Default model bumped: `claude-opus-4.7` → `claude-opus-4.8`**
  - `settings/cli.json` `chat.defaultModel` updated
  - `steering/AGENTS.md` "Adaptive Thinking" section updated
  - `steering/tech.md` "Kiro CLI Tooling" section updated
  - README "Configuration" section updated
  - The historical `4.6 → 4.7` migration note in `skills/amazon-bedrock/references/model-migration.md` is kept intentionally — it documents prior migration history, not the current default

### Added

- **Full `deploy.sh` contract** specified in `steering/aws-standards.md`. Every project's `deploy.sh` MUST follow it:
  - **Flags**: `--profile <name>` (defaults to `default`), `--domain <fqdn>`, `--delete`, `-y`/`--yes`, `-h`/`--help`
  - **Per-profile state** in `.deploy-state.json` (gitignored). When `--domain` is passed, the value is saved keyed by AWS profile. Subsequent runs without `--domain` recall the saved value for the current profile.
  - **Deep-cleanup on `--delete`**: empties + deletes S3 buckets, deletes CloudWatch log groups, removes Route53 records the stack added (without deleting the zone), deletes ACM certificates the stack created, deletes SQS/SNS/EventBridge/ECR resources owned by the stack, detaches and deletes IAM roles + policies. Discovery is by tag (`project=<name>`), never by name prefix.
  - **`-y` auto-confirm flag**: skips every interactive prompt (intended for CI-like usage and `master-demo`)
  - **Multi-project safety in shared AWS accounts**: discovery by tag (NOT by name prefix), surgical Route53 record deletion (never delete the hosted zone if shared), pre-flight resource list shown before deletion, `CDKToolkit` bootstrap stack is NEVER destroyed by `deploy.sh --delete`
- **Reference template**: `skills/deploy.sh.template` fully rewritten (330 lines) implementing the contract end-to-end
- **`skills/deploy-on-aws.md`** updated to summarize the contract and link back to the canonical rule in `steering/aws-standards.md`

### Why

The previous `deploy.sh` contract was minimal (`--profile`, `--delete`). Three real-world pain points led to this expansion:

1. **Manual domain re-typing**: every redeploy required passing `--domain` again. Now saved per-profile in `.deploy-state.json`.
2. **Orphaned resources after `cdk destroy`**: non-empty S3 buckets, retained CloudWatch log groups, lingering ACM certs. Now `--delete` deep-cleans by tag.
3. **Cross-project blast radius in shared AWS accounts**: deleting a stack could nuke Route53 records or ACM certs owned by sibling projects. Now discovery is tag-based and the `CDKToolkit` is explicitly excluded from `--delete`.

## [0.10.3] - master-demo speed optimization

### Changed

- **`master-demo` rebuilt for speed** — total time from "user describes the build" to "all endpoints tested and CORS verified" must fit under **10 minutes**. New `SPEED RULES (10-MINUTE BUDGET)` section in the prompt with 9 concrete speedups in priority order:
  - Skip Kiro Specs phase (replace with 3-bullet inline plan; biggest win)
  - HTTP API instead of REST API (faster deploy, native CORS, lower cold start)
  - DynamoDB PAY_PER_REQUEST (no provisioned capacity)
  - Single stack, no nested stacks
  - Inline Lambda code or single-file `PythonFunction`, no Lambda Layers
  - `cdk deploy --require-approval never`, skip `cdk diff`
  - Unit tests off the critical path (post-deploy endpoint sweep IS the test suite)
  - Plain `logging.getLogger`, not Lambda Powertools
  - Skip cdk-nag during demo, run after if asked
- Expanded NEVER list with 8 new explicit overrides of base steering rules: AppRegistry, Powertools, X-Ray, DLQ + idempotency, Layers, resource tagging, Cognito/auth, request models, cdk-nag, Kiro Specs. Each entry calls out the base rule it's overriding and why master-demo's "demo only" scope authorizes the override.
- `welcomeMessage` updated to 185 chars and signals speed mode: "master-demo ready. AWS serverless, <10min budget. No UI/WAF/AppRegistry/Powertools/X-Ray/cdk-nag/Kiro-Specs..."

### Why

Live demos compete for attention. A 30-minute build loses the room. The 10-minute budget forces decisions about which production-grade rules add demo-time noise (cdk-nag, AppRegistry, Powertools observability stack, full Kiro Spec phase) and which stay (CORS verification, endpoint testing, default account, no WAF/Route53/custom domains). The base steering docs still apply to production projects — master-demo's overrides are scoped to the agent itself.

## [0.10.2] - AWS Support Case Ban

### Added

- **`AWS Support Case Ban (STRICT)`** — new section in `steering/post-task-recommendations.md` alongside the existing CI/CD and Git Hook bans. Hard rule: agents NEVER auto-open AWS Support cases (technical, account/billing, service-limit-increase) or call Service Quotas API for quota requests without explicit user instruction. When a quota wall is hit, surface the limit and recommend the user open the case manually.
- Mirror cross-reference added to `steering/aws-agent-toolkit.md` ("AWS Support API Guard" section) since `aws-mcp-server` exposes the AWS Support API. The MCP-over-CLI rule does NOT authorize unattended case creation.

## [0.10.1] - master-demo agent

### Added

- **`master-demo` orchestrator agent** for live serverless backend demos. Showcases parallel subagent execution as a teaching tool. Hard scope:
  - ALWAYS: AWS serverless, default AWS account, post-deploy endpoint sweep, CORS verification (preflight + actual), parallel subagents, OpenAPI 3 native, can inspect public frontend pages to design matching backends
  - NEVER: UI code, browser testing (Cypress/Playwright), WAF, Route53/custom domains/ACM certs, ServiceCatalog AppRegistry (explicit override of the base aws-standards rule — demos skip it), CI/CD pipelines
- 9 subagents available: `serverless` (primary), `architect`, `data`, `security`, `testing`, `devops`, `docs`, `research`, `ai-builder`
- Keyboard shortcut: `shift+m`
- 5 MCP servers (mirror of master): `aws-mcp-server`, `github`, `web-search`, `context7`, `sequentialthinking`
- README agent table updated: 15 → 16 agents
- AWS MCP Server count: "All 15 agents" → "All 16 agents"
- AGENTS.md "When to Use Which Agent" updated with `master-demo`

## [0.10.0] - First public release

A multi-agent AWS development environment for the Kiro CLI. Includes a master orchestrator that delegates to 12 specialist subagents, 16 always-available steering docs, 24 skills covering AWS patterns and custom workflows, and a curated MCP server stack centered on the AWS Agent Toolkit.

### Agents (15)

- **Orchestrators** — `master` (default, ctrl+1), `web-builder`, `ai-builder`
- **Specialists** — `serverless`, `frontend`, `testing`, `cypress`, `architect`, `data`, `devops`, `security`, `docs`, `image-gen`, `research`, `google-workspace`

The master agent runs up to 4 subagents in parallel and returns consolidated results. `web-builder` and `ai-builder` are themselves orchestrators that delegate frontend/backend/AI work to the relevant specialists.

### Steering Docs (16, always-loaded)

Accessibility, AGENTS, API standards, AWS Agent Toolkit, AWS standards, development workflow, error handling, Kiro CLI troubleshooting, MCP server preference, performance optimization, post-task recommendations, product, Python standards, security policies, session continuity, structure, tech, troubleshooting — plus the meta-rule `personal-rules-protocol` that drives self-evolving local rules.

### Skills (24)

- **Custom (8)** — AWS serverless patterns, CDK infrastructure, React frontend, testing patterns, deploy-on-aws, AWS architecture diagrams (draw.io XML), AWS diagram PNG (awsdac), personal rules management
- **AWS Agent Toolkit (16)** — Lambda+API GW, Lambda+DynamoDB, debugging timeouts, CloudFront routing, serverless decision guide, S3 security, IAM, Secrets Manager, observability, CloudWatch alarms, app failure troubleshooting, Bedrock, billing/cost, CloudFormation, messaging/streaming, MCP tool discovery

### MCP Servers

- `aws-mcp-server` (Agent Toolkit for AWS) — single managed entry point for all AWS interactions on every agent
- `github` — GitHub API operations (mandated over `gh` CLI)
- `context7` — live library docs
- `playwright`, `chrome-devtools`, `browser-lens` — browser automation and CSS debugging
- `shadcn`, `21st-dev-magic`, `figma-framelink` — UI generation and design-to-code
- `sequentialthinking` — structured reasoning chains
- `bedrock-image-mcp-server` — image generation via Nova Canvas + SD 3.5
- `duckduckgo` — privacy-first web search
- `google-drive` — read-only Google Workspace access

### Self-Evolving Personal Rules

When the user states a preference using "always / never / from now on / I prefer …" OR repeats a preference 2+ times in a session, the agent proposes saving it as a `personal-<topic>.md` steering doc. Personal rules:

- Are gitignored (`steering/personal-*.md`, `agents/personal-*.json`, `prompts/personal-*.md`)
- ALWAYS win over base rules on the user's machine
- Have built-in PII/credentials guard (refuses to save AWS keys, API tokens, emails, phone numbers, JDBC URLs, private keys)
- Surface stale entries (>60 days) for review

### Tooling Standards

- **CDK in Python only** — never TypeScript for infrastructure
- **TypeScript only for React frontends**
- **Python 3.14** Lambda runtime across all agents and templates
- **`deploy.sh` is the only deployment method** — no CI/CD pipelines, no git hooks (both explicitly banned)
- **MCP-over-CLI rule** — github MCP for github.com operations (never `gh`); `aws-mcp-server` for AWS (never bare `aws` CLI)
- **`./validate.sh`** — local pre-push validation. Validates all 15+ agent JSONs, JSON syntax, bash syntax, and gitignore privacy guard.
- **Documentation Sync rule** — `CHANGELOG.md` and `README.md` updates ship in the same commit as the change that affects them

### Default Configuration

- `chat.defaultAgent`: `master`
- `chat.defaultModel`: `claude-opus-4.8`
- `chat.enableSubagent`: `true`
- `chat.enableThinking`: `true`
- `chat.enableTodoList`: `true`
- `toolSearch.enabled`: `true`
