---
inclusion: auto
name: deploy-on-aws
description: 'Deploy applications to AWS via deploy.sh. Triggers on phrases like: deploy to AWS, deploy.sh, build me a deploy script, host on AWS, run this on AWS, AWS architecture, estimate AWS cost, generate infrastructure. Analyzes any codebase and deploys to optimal AWS services.'
version: 1
---

# Deploy on AWS

Take any application and deploy it to AWS with minimal user decisions.

## Philosophy

**Minimize cognitive burden.** User has code, wants it on AWS. Pick the most straightforward services. Don't ask questions with obvious answers.

## Workflow

1. **Analyze** - Scan codebase for framework, database, dependencies
2. **Recommend** - Select AWS services, concisely explain rationale
3. **Estimate** - Show monthly cost before proceeding
4. **Generate** - Write IaC code with security defaults applied
5. **Quality Gate** - Run the [Pre-Deployment Quality Gate from `development-workflow.md`](../../steering/development-workflow.md#pre-deployment-quality-gate): lint (zero warnings), build (zero warnings), unit tests (≥90% coverage), Playwright E2E (target 100%), no deprecation notices, no critical/high vulnerabilities
6. **Deploy** - Run security checks (cdk-nag), then execute via `deploy.sh`

## Defaults

Default to **dev-sized** (cost-conscious: small instance sizes, minimal redundancy, single-AZ) unless user says "production-ready".

## Known Alternative: AWS Amplify Gen 3

AWS Amplify relaunched (GA, re:Invent 2026) on PostgreSQL + Better Auth + PostgREST instead of AppSync+DynamoDB, with one-command (`aws amplifygen3 deploy`) deploys, SSR framework detection, and direct `psql`/Drizzle/Prisma access. This is a genuinely different, managed-platform path than this skill's CDK+`deploy.sh` pattern. **Don't switch the default** — this repo's CDK-defined CloudFront+S3+Cognito(+DynamoDB) pattern stays the default deployment target. If a user explicitly asks for Amplify or a managed Postgres+Auth path, it's a legitimate option to point them to, with two caveats: it uses a new tiered pricing model (Basic free / Pro $20/mo / Pro Plus $45/mo, usage allowances with capped overage, S3/Bedrock billed separately) rather than Amplify's historical pure usage-based billing, and there is no documented migration path from Amplify Gen 1/2 to Gen 3.

## MCP Server Usage (AWS Agent Toolkit)

Use the unified **AWS MCP Server** (`aws-mcp-server`, via `mcp-proxy-for-aws`) for all AWS interactions. Resolve the actual callable tool name via `tool_search` before invoking any of these — see `steering/aws-agent-toolkit.md` → "Resolving the correct tool name" if a call fails with "Tool is not available":

- **Architecture decisions**: the AWS docs-search tool (`search_documentation`, filter by `agent_skills`) and the skill-retrieval tool (`retrieve_skill`) to load curated guidance before designing
- **API knowledge**: the AWS docs-search tool (topic `current_awareness` or `reference_documentation`) to verify the exact API/CLI syntax — never guess. There is no dedicated "suggest commands" tool; docs search is the current path for this.
- **Cost estimates**: the sandboxed-Python tool (`run_script`) to invoke the Pricing API or Cost Explorer directly — this is the only AWS-API-call tool now (`call_aws` was removed Aug 31, 2026). **Always present costs before generating IaC** so the user can adjust before committing
- **IaC validation**: the sandboxed-Python tool (`run_script`) for sandboxed Python checks (e.g., synth a CDK stack and inspect the template)

## deploy.sh Contract (MANDATORY)

Every project ships a `deploy.sh` at the root following the full contract documented in `steering/aws-deploy-contract.md`. Reference template: `skills/deploy-on-aws/references/deploy.sh.template`.

Required flags:

| Flag               | Purpose                                                                  |
| ------------------ | ------------------------------------------------------------------------ |
| `--profile <name>` | AWS profile (defaults to `default`)                                      |
| `--domain <fqdn>`  | Custom domain (saved per profile, recalled next run)                     |
| `--delete`         | Tear down stack AND deep-clean orphans (S3, log groups, ACM certs, etc.) |
| `-y` / `--yes`     | Auto-confirm — skip every prompt                                         |
| `-h` / `--help`    | Show usage                                                               |

Per-profile state lives in `.deploy-state.json` (gitignored). When the user re-runs `deploy.sh` without `--domain`, the value saved for the current profile is recalled. Add `.deploy-state.json` to `.gitignore`.

Multi-project safety: `--delete` discovers resources by the `project=<name>` tag (NOT by name prefix). Resources without that tag are never touched, so sibling projects in the same account are safe. The `CDKToolkit` bootstrap stack is never destroyed by `deploy.sh --delete`.

`-y` is intended for CI-like or fast-iteration usage. Without `-y`, the script prompts at every destructive step.

### Use Agent Output Side Channels (Kiro CLI 2.3.0+)

When `deploy.sh` runs verbose tools (cdk synth, cdk deploy, npm run build), use the side channels so the **user sees full progress in the TUI** while the **agent's context stays lean** (only summary lines):

```bash
#!/usr/bin/env bash
# deploy.sh — uses Kiro CLI side channels when present
set -euo pipefail

# Detect side channels (only set when invoked by Kiro agent)
DISPLAY_OUT="${AGENT_DISPLAY_OUT:-/dev/stderr}"
CONTEXT_OUT="${AGENT_CONTEXT_OUT:-/dev/null}"

# Verbose: stream to user TUI but NOT to agent context
echo "==> cdk synth"
cdk synth --profile "$PROFILE" 2>&1 | tee "$DISPLAY_OUT" > /dev/null

echo "==> cdk deploy"
cdk deploy --all --profile "$PROFILE" --require-approval never 2>&1 | tee "$DISPLAY_OUT" > /dev/null

# Concise: summary the agent SHOULD see (via agent_notes)
STACK_NAME=$(cdk list --profile "$PROFILE" | head -1)
ENDPOINT=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" --profile "$PROFILE" \
  --query 'Stacks[0].Outputs[?OutputKey==`ApiEndpoint`].OutputValue' \
  --output text)

cat <<EOF > "$CONTEXT_OUT"
Stack: $STACK_NAME — DEPLOYED
Profile: $PROFILE
Region: ${AWS_REGION:-us-east-1}
API endpoint: $ENDPOINT
EOF

# Plain stdout — captured normally, agent sees this too
echo "✓ Deploy complete"
```

How the channels behave:

| Channel              | User TUI | Agent context             | Use for                                                             |
| -------------------- | -------- | ------------------------- | ------------------------------------------------------------------- |
| stdout (default)     | shown    | included                  | brief summary lines (one-liners)                                    |
| `$AGENT_DISPLAY_OUT` | shown    | NOT included              | verbose logs (cdk synth, build output)                              |
| `$AGENT_CONTEXT_OUT` | shown    | included as `agent_notes` | structured facts the agent needs (stack name, endpoint URL, status) |

Always fall back gracefully: `${AGENT_DISPLAY_OUT:-/dev/stderr}` works when not invoked by Kiro.

## Principles

- Concisely explain why each service was chosen
- Always show cost estimate before generating code
- Apply security defaults automatically (encryption, private subnets, least privilege)
- Run IaC security scans (cdk-nag, cfn-nag) before deployment
- Don't ask "Lambda or Fargate?" — just pick the obvious one
- If genuinely ambiguous, then ask
- Use the FREE AWS-owned key when a service offers one as default (e.g., DynamoDB); otherwise the AWS-managed key (`aws/service-name`) is ALWAYS preferred over customer-managed — both are paid KMS keys, but AWS-managed has no monthly fee — unless there's a specific compliance requirement
