---
name: mcp-builder
description: Guide for creating high-quality MCP (Model Context Protocol) servers that enable agents to interact with external services through well-designed tools. Use when building a new MCP server to integrate an external API or service, whether in Python (FastMCP) or Node/TypeScript (MCP SDK) — not for configuring or troubleshooting an MCP server that already exists, see mcp-tool-discovery for that.
version: 1
---

> **Provenance**: Vendored and trimmed from Anthropic's public `anthropics/skills` repository (`skills/mcp-builder/SKILL.md`, Apache License 2.0), fetched 2026-12-17. Changes from the original: dropped the two large per-language implementation-guide reference files (`node_mcp_server_v2.md`, `node_mcp_server.md` for the legacy v1 SDK, `python_mcp_server.md`) and the `evaluation.md` reference file — all four are large, SDK-API-surface-specific documents that go stale as the MCP SDKs evolve, so this skill now points at the live SDK docs directly instead (same URLs the original skill already recommended fetching first). Kept `reference/mcp_best_practices.md` verbatim — it's stable, protocol-level guidance, not SDK-version-specific. Reworded tool references (`WebFetch`) to this environment's equivalents and added the "Kiro usage" section below. See `skills/mcp-builder/LICENSE.txt` for the full license text.

# MCP Server Development Guide

## Overview

Create MCP (Model Context Protocol) servers that enable agents to interact with external services through well-designed tools. The quality of an MCP server is measured by how well it enables an agent to accomplish real-world tasks.

## Kiro usage

This skill is for building a **new** MCP server from scratch (e.g., a custom wrapper around an internal API, or a service with no existing MCP server) — most of this repo's agents only *configure* and *consume* existing MCP servers (see each agent's `mcpServers` block and `steering/mcp-server-preference.md`). If the task is "why won't this MCP server connect" or "which MCP tool covers X," use `skills/mcp-tool-discovery/SKILL.md` instead; this skill is for the opposite direction — writing one. Use `web_fetch` wherever this skill says `WebFetch`.

---

# Process

## 🚀 High-Level Workflow

Creating a high-quality MCP server involves four main phases:

### Phase 1: Deep Research and Planning

#### 1.1 Understand Modern MCP Design

**API Coverage vs. Workflow Tools:**
Balance comprehensive API endpoint coverage with specialized workflow tools. Workflow tools can be more convenient for specific tasks, while comprehensive coverage gives agents flexibility to compose operations. Performance varies by client — some clients benefit from code execution that combines basic tools, while others work better with higher-level workflows. When uncertain, prioritize comprehensive API coverage.

**Tool Naming and Discoverability:**
Clear, descriptive tool names help agents find the right tools quickly. Use consistent prefixes (e.g., `github_create_issue`, `github_list_repos`) and action-oriented naming.

**Context Management:**
Agents benefit from concise tool descriptions and the ability to filter/paginate results. Design tools that return focused, relevant data.

**Actionable Error Messages:**
Error messages should guide agents toward solutions with specific suggestions and next steps.

#### 1.2 Study MCP Protocol Documentation

**Navigate the MCP specification:**

Start with the sitemap to find relevant pages: `https://modelcontextprotocol.io/sitemap.xml`

Then fetch specific pages with `.md` suffix for markdown format (e.g., `https://modelcontextprotocol.io/specification/draft.md`).

Key pages to review:
- Specification overview and architecture
- Transport mechanisms (streamable HTTP, stdio)
- Tool, resource, and prompt definitions

#### 1.3 Study Framework Documentation

**Recommended stack:**
- **Language**: TypeScript (high-quality SDK support and good compatibility across clients; AI models are good at generating TypeScript code, benefiting from its broad usage, static typing and good linting tools). Python (FastMCP) is equally fine, and is this repo's own default for backend work — pick whichever matches the target codebase's existing language.
- **Transport**: Streamable HTTP for remote servers, using stateless JSON (simpler to scale and maintain than stateful sessions and streaming responses). stdio for local servers.

**Load framework documentation:**

- **MCP Best Practices**: [📋 View Best Practices](./reference/mcp_best_practices.md) — core guidelines, stable across SDK versions

**For TypeScript:**

The TypeScript SDK has two major versions. Pick one before writing code:
- **v2** (`@modelcontextprotocol/server`): the current stable release. Use it for new servers.
- **v1** (`@modelcontextprotocol/sdk`): receives bug and security fixes only. Use it only when the project's `package.json` already depends on `@modelcontextprotocol/sdk`, or migrate that project with `npx @modelcontextprotocol/codemod@latest v1-to-v2 .`

If the project already uses v1, tell the user once, in a sentence or two, that v2 is the current stable release, that v1 receives only bug and security fixes, and that the codemod above migrates the project. Then continue with v1 unless the user asks to migrate. Don't mix the two in one project — v1 code samples (imports from `@modelcontextprotocol/sdk/...`) don't apply to v2.

- **TypeScript SDK (v2)**: fetch `https://raw.githubusercontent.com/modelcontextprotocol/typescript-sdk/main/README.md`; the full docs index is `https://ts.sdk.modelcontextprotocol.io/v2/llms.txt`
- For v1 projects only: fetch `https://raw.githubusercontent.com/modelcontextprotocol/typescript-sdk/v1.x/README.md`

**For Python:**
- **Python SDK**: fetch `https://raw.githubusercontent.com/modelcontextprotocol/python-sdk/main/README.md`

#### 1.4 Plan Your Implementation

**Understand the API:**
Review the service's API documentation to identify key endpoints, authentication requirements, and data models. Use web search and `web_fetch` as needed.

**Tool Selection:**
Prioritize comprehensive API coverage. List endpoints to implement, starting with the most common operations.

---

### Phase 2: Implementation

#### 2.1 Set Up Project Structure

Fetch the SDK README for the chosen language (links above) for project setup, module organization, and dependency guidance — it covers this better and more currently than any static copy would.

#### 2.2 Implement Core Infrastructure

Create shared utilities:
- API client with authentication (secrets from env vars or SSM/Secrets Manager per `steering/security-policies.md` — never hardcoded)
- Error handling helpers
- Response formatting (JSON/Markdown)
- Pagination support

#### 2.3 Implement Tools

For each tool:

**Input Schema:**
- Use Zod (TypeScript) or Pydantic (Python)
- Include constraints and clear descriptions
- Add examples in field descriptions

**Output Schema:**
- Define `outputSchema` where possible for structured data
- Use `structuredContent` in tool responses (TypeScript SDK feature)
- Helps clients understand and process tool outputs

**Tool Description:**
- Concise summary of functionality
- Parameter descriptions
- Return type schema

**Implementation:**
- Async/await for I/O operations
- Proper error handling with actionable messages
- Support pagination where applicable
- Return both text content and structured data when using modern SDKs

**Annotations:**
- `readOnlyHint`: true/false
- `destructiveHint`: true/false
- `idempotentHint`: true/false
- `openWorldHint`: true/false

---

### Phase 3: Review and Test

#### 3.1 Code Quality

Review for:
- No duplicated code (DRY principle)
- Consistent error handling
- Full type coverage
- Clear tool descriptions

#### 3.2 Build and Test

**TypeScript:**
- Run `npm run build` to verify compilation
- Test with MCP Inspector: `npx @modelcontextprotocol/inspector`

**Python:**
- Verify syntax: `python -m py_compile your_server.py`
- Test with MCP Inspector

#### 3.3 Wire It Into an Agent

Once the server builds and passes MCP Inspector, add it to the target agent's `mcpServers` block in its `agents/<name>.json` and confirm it connects per this repo's own conventions — see `steering/mcp-server-preference.md` and, if the new server's tools are getting hidden rather than erroring, the GitHub-MCP scope note in `README.md` → Troubleshooting for the general pattern (classic-vs-fine-grained-token-style scope hiding isn't GitHub-specific).

---

### Phase 4: Create Evaluations

After implementing your MCP server, test whether an agent can actually use it to answer realistic, complex questions it couldn't answer without the tool.

1. **Tool Inspection**: list the available tools and understand their capabilities.
2. **Content Exploration**: use READ-ONLY operations to explore available data.
3. **Question Generation**: write 10 complex, realistic questions a real user of this integration would ask — each independent of the others, answerable with read-only calls, requiring multiple tool calls, and verifiable by exact string comparison (and stable: the answer shouldn't change over time).
4. **Answer Verification**: solve each question yourself against the live server to confirm the answer before trusting it as a test fixture.

Keep these as a short markdown or JSON list in the project the server lives in — this repo has no separate eval-running tooling for this, so there's no fixed output format to match; pick whatever the target project's own test suite (pytest/Jest/Vitest, per `steering/testing-patterns.md`) can consume.

---

# Reference Files

- [📋 MCP Best Practices](./reference/mcp_best_practices.md) — server/tool naming conventions, response format guidelines, pagination, transport selection, security, and error-handling standards. Load this during Phase 1–2.

For anything else (language-specific implementation patterns, the MCP protocol spec itself), fetch it live from the URLs in Phase 1.3 above rather than looking for a vendored copy — none is bundled here, by design, so this skill doesn't carry stale SDK-version-specific code once those SDKs move on.
