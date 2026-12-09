---
inclusion: auto
name: development-quality-gates
description: 'Build/test/lint quality gates and engineering standards: daily dependency upgrades, package management, pre-deployment quality gate (lint, build, pytest coverage, Playwright E2E, deprecations, audits), Playwright E2E standards (data-testid, storageState, no waitForTimeout), testing standards and test organization, property-based testing (fast-check, hypothesis), documentation requirements, code review checklist, /code onboarding. Use when building, testing, linting, upgrading dependencies, reviewing code, writing property or invariant tests, or preparing a deployment.'
---

# Development Quality Gates & Standards

> Core interaction rules (specs-first, TODO lists, timestamps, response format) live in
> `development-workflow.md` (always loaded). This doc holds the build/test/quality detail.

## Package Management

- Upgrade all packages to latest versions before starting work
- Keep AWS CLI, CDK CLI, Q CLI updated
- Use latest Python and pip versions
- Always use the latest versions of ALL libraries (npm, pip, etc.) — never pin to old versions unless there's a documented compatibility issue

## Daily Maintenance (MANDATORY — at least once per day)

When working on any project across multiple sessions, perform this maintenance at least once per day:

1. **Upgrade all dependencies** across the entire project to their latest versions
   - For each upgraded library, research all changes between the old and new version
   - Apply any required code changes due to API changes, renamed methods, or removed features
   - Verify no deprecated usage remains after the upgrade
2. **Lint all source files** — fix all errors, warnings, and deprecation notices (zero tolerance)
3. **Remove dead code** — unused imports, unreachable code, commented-out blocks
4. **Update README.md** — ensure documentation reflects the current state of the project (dependencies, setup steps, architecture changes)
5. **Build/compile verification** — confirm the project builds cleanly with zero warnings

## Code Quality

**Shell Scripts**:

- Make testable without human intervention (use `-y` flags)
- No interactive prompts in automation scripts

**Python Code** - Fix these issues automatically:

- Unused imports
- Catching general `Exception`
- Direct library imports
- Import ordering
- Lazy % formatting in logging
- Log injection (CWE-117, 93)
- Naive datetime objects

**Build Quality**:

- Fix ALL eslint errors/warnings before deploy
- Run build commands once and check exit codes
- Delete temporary Python files after execution
- `cdk synth`, `npm run build`, and `python -m py_compile` must complete with ZERO errors, ZERO warnings, and ZERO deprecation notices
- If any deprecation warnings appear, upgrade the offending library or fix the usage before proceeding
- All code MUST be successfully compiled or built before considering it complete and ready for testing

## Pre-Deployment Quality Gate

Before every significant deployment, ALL of the following must pass:

1. **Lint**: `npm run lint` (zero errors/warnings) + `pylint`/`flake8` (zero errors)
2. **Build**: `npm run build` with zero warnings, `cdk synth` with zero warnings
3. **Unit tests**: `pytest --cov --cov-fail-under=90` + `npx vitest --coverage`
4. **Playwright E2E**: `npx playwright test` — target 100% coverage via `playwright-coverage` or `monocart-coverage-reports`
5. **No deprecations**: All build/synth/test output must be free of deprecation notices
6. **Dependency audit**: `npm audit` and `pip audit` with zero critical/high vulnerabilities

Do NOT deploy if any step fails. Fix first, then deploy.

## Validation

```bash
# Check Python code
pylint your_file.py
flake8 your_file.py

# Check JavaScript/TypeScript
npm run lint
```

## Onboarding to an Existing Project

When opening an unfamiliar codebase for the first time, run `/code overview` for a structural snapshot (symbols, top-level files, language breakdown, entry points) — faster than reading the README + grepping, works on 18 languages out of the box. For deeper exploration: `/code search <symbol>`, `/code overview --silent`, and the `code` tool's AST-based `pattern_search`/`pattern_rewrite` (safer than regex for refactors).

## Testing Standards

**Lambda Functions** - Unit tests with pytest:

```python
import pytest
from moto import mock_dynamodb
from your_function import lambda_handler

@mock_dynamodb
def test_lambda_handler():
    # Test implementation
    pass
```

**API Endpoints** - Integration tests:

```python
def test_api_endpoint():
    response = requests.post(api_url, json=test_data)
    assert response.status_code == 200
    assert response.json()["status"] == "success"
```

**React Components** - Component tests with Jest/Vitest:

```typescript
import { render, screen } from '@testing-library/react'
import { Button } from './Button'

test('renders button with text', () => {
  render(<Button>Click me</Button>)
  expect(screen.getByText('Click me')).toBeInTheDocument()
})
```

**Test Organization**:

- Lambda tests: `cdk-backend/lambda/functions/function_name/test_function_name.py`
- React tests: `frontend/src/components/__tests__/Component.test.tsx`
- Integration tests: `tests/integration/`
- Playwright E2E tests: `tests/e2e/*.spec.ts`
- Playwright Page Objects: `tests/e2e/pages/*.ts`

**Property-Based Testing** - For pure functions, add a property test alongside the example tests:

- JS/TS + Vitest → **`fast-check`** (generates hundreds of inputs per run and shrinks failures to a minimal repro; less universally known than `hypothesis` but the standard choice for Vitest/Jest)
- Python + pytest → **`hypothesis`** (`@given(...)` composes directly with a normal `def test_...` — name the file `test_<subject>_pbt.py`)

```python
from hypothesis import given, strategies as st

@given(st.text(min_size=1))
def test_slugify_round_trips_and_satisfies_contract(raw: str) -> None:
    slug = slugify(raw)
    assert re.fullmatch(r"[a-zA-Z0-9._~-]+", slug) or slug == ""
    assert slugify(slug) == slug  # idempotent
```

Strongest candidates: encode/decode round-trips, slug/ID generation, pricing and tax
math, validation and sanitization helpers, geometry, rate-limit/flood counters,
aggregate calculations — and specifically the **Python↔TypeScript serialization contract**
in `api-standards.md` (a round-trip property test is the natural way to catch a
`.nullable()` vs `.optional()` mismatch before it ships).

Assert **invariants**, not a restatement of the implementation:

- round-trip — `decode(encode(x)) === x`
- output always satisfies a contract — e.g. a slug always matches `[a-zA-Z0-9._~-]+`
- idempotence — `normalize(normalize(x)) === normalize(x)`
- total — never throws, never returns `undefined`, for any input in the domain

Property tests **complement** example tests: keep concrete cases as regression pins for
known-tricky values, and pin cross-language parity with a **shared fixed fixture**
rather than generated data (generated inputs can't force two languages to agree on the
same number).

Do NOT reach for property testing on React components, AWS-integration code, or anything
needing mocks — use Vitest/RTL, pytest+moto, and Playwright there. Generated data through
a mock is slow and asserts very little.

Property tests count toward the coverage targets in "Pre-Deployment Quality Gate" below —
they run in the same `pytest --cov` / `npx vitest --coverage` invocation, no separate step.

## Playwright E2E Standards

**Playwright is mandatory for all E2E testing.**

**Selectors**: Always use `data-testid` attributes — never class, id, or tag. Prefer `page.getByTestId()` over `page.locator()` for testid lookups.
**Isolation**: Each test runs independently. Use `test.beforeEach`, never `test.afterEach` for cleanup. Set `fullyParallel: true` in `playwright.config.ts`.
**Auth**: Programmatic login via API + `storageState` — never UI login. Save state once in a setup project, reuse across all tests via `use.storageState`.
**Waiting**: Never `page.waitForTimeout(ms)`. Use `expect(locator).toBeVisible()` (auto-retries), `page.waitForResponse()`, or `expect.poll()`.
**Config**: Set `baseURL` in `playwright.config.ts`. Use environment variables (process.env) for secrets, NOT a `cy.env()` equivalent.
**Coverage**: Target 100%. Use `playwright-coverage` or Chromium V8 coverage with `monocart-coverage-reports`.
**Accessibility**: Use `@axe-core/playwright` library inside specs (no separate a11y MCP needed).
**Parallel**: For multiple browser sessions via the Playwright MCP, pass `--isolated` to avoid the persistent-profile single-browser lock.
**Page Object fields (Playwright 1.65+)**: TypeScript class fields now follow `useDefineForClassFields` from `tsconfig.json`, same as `tsc`. A Page Object that initializes a locator field inline from a constructor-parameter property fails at runtime (`Cannot read properties of undefined`), because the field initializer runs before the constructor body:
```ts
class LoginPage {
  readonly submit = this.page.getByRole('button', { name: 'Submit' }); // breaks
  constructor(private readonly page: Page) {}
}
```
Fix: move locator initialization into the constructor body, or set `"useDefineForClassFields": false` in `tsconfig.json`.
**Node version**: Playwright no longer tests against Node 20 (use 22, 24, or 26) — matches this project's Node 22.22+ baseline.

## Documentation Requirements

- Every project MUST have a README.md with: purpose, prerequisites, setup, deployment, architecture overview
- Every Lambda function MUST have a docstring explaining its trigger, input, output, and side effects
- Every React component MUST have a JSDoc comment describing its props and usage
- Every API endpoint MUST be documented in an OpenAPI spec or GraphQL schema with descriptions

## Code Review Checklist

Before considering any feature complete, verify:

- [ ] All new components have `data-testid` attributes for Playwright selectors
- [ ] All new API endpoints are documented in the OpenAPI spec
- [ ] All new Lambda functions use Powertools (Logger, Tracer, Metrics)
- [ ] All new DynamoDB operations use parameterized queries (no string concatenation)
- [ ] No hardcoded values — all config via env vars or SSM
- [ ] No `console.log` in production code — use structured logging
- [ ] Accessibility: keyboard navigable, proper ARIA, color contrast passes
- [ ] Pure functions with round-trip/idempotence/contract invariants have a property test (`fast-check`/`hypothesis`), not just example cases

**Kiro reviewer** (`/review`, CLI 3.8.0+, public preview) is a built-in, narrower-scope complement to this checklist and to the `semantic_reviewer` subagent — it diffs the current branch against its base and flags findings by severity, honoring a repo-root `REVIEW.md`/`REVIEW_RULES.yaml`. It only runs in local default-agent sessions (not cloud sessions, plan mode, or custom agents), is capped at 50 files/8,000 lines/200KB diff and 10 reviews/day/user, and is Claude Sonnet 5.5-only during preview. Use it for a quick, built-in pass; still use `semantic_reviewer` as the subagent review step for anything those caps don't cover or that needs a fresh, unanchored context.
