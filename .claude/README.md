# .claude configuration

## Authority

`CLAUDE.md` (project root) has highest priority. No agent, skill, or archived file may override it.

## Active rule set

| File | Purpose |
|------|---------|
| `../CLAUDE.md` | Root rules: SOC, TDD gates, CI gate, TypeScript, git policy, agents policy |
| `rules/MIS-INTEGRATION.md` | MIS-specific: ID guards, pingMis, dates, pagination, CRUD contract |

## Active agents

| File | Purpose |
|------|---------|
| `agents/architect.md` | Architecture review (opt-in) |
| `agents/tdd-orchestrator.md` | TDD cycle orchestration (opt-in) |

## Active skills (commands)

| Directory | Purpose |
|-----------|---------|
| `skills/architecture-decision-records/` | Record architectural decisions |
| `skills/brainstorm/` | Requirements discovery |
| `skills/design/` | System and component design |
| `skills/estimation/` | Effort estimation |
| `skills/git-commit-message/` | Generate commit messages |
| `skills/handover/` | Session context handover |
| `skills/implement/` | Feature implementation workflow |
| `skills/index-repo/` | Repository index (token reduction) |
| `skills/index-repo-py/` | Repository index for Python projects |
| `skills/pr-describe/` | PR title and description |
| `skills/solution-architect/` | Architecture from PRD |
| `skills/spec/` | Feature spec discovery |
| `skills/specify/` | Feature spec generation |
| `commands/code-review.md` | GitLab MR review orchestrator |
| `commands/code-review-subagent.md` | MR review subagent protocol |

## Archived (inactive)

Moved to `archive/` — not loaded, not active. Do not reference these as authoritative.

| Path | Reason |
|------|--------|
| `archive/agents/flutter-reviewer.md` | Flutter/Dart — irrelevant to this TS project |
| `archive/skills/python-fastapi-developer/` | FastAPI — not primary project stack |
| `archive/skills/mcp-builder/` | Generic MCP tool — not project-specific |
| `archive/skills/database-designer/` | Generic DB designer — not project-specific |
| `archive/skills/tdd/` | References pytest/Pants — project uses Jest |
| `archive/skills/solution-architect-references/` | Generic deployment/tech-stack references |
