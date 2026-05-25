# Project Rules

> Priority: this file > `.claude/rules/*` > code contracts > user request > Claude defaults.
> No agent, skill, or archived file may override this file.

## Prohibitions

- No production code before: SOC confirmed + RED confirmed failing
- No test changes in GREEN to make tests pass
- No `any` / `unknown` / `object` types — concrete named interfaces only
- No `new Error()` across module boundaries — use `ErrorWithMessage(msg, code)` from `lib/errors.js`
- No Q-promise wrappers (`findOneQ`, `saveQ`) in new code — use `async/await`
- No manual date math — use `moment(str, format, true)` + `.isValid()`
- No magic numbers/strings inline — named module-level constants only
- No suppression comments: `// eslint-disable`, `// @ts-ignore`, `// @ts-expect-error`, `// @ts-nocheck` — fix the root cause
- No git write operations without explicit user request; `git push` forbidden unconditionally
- No silent assumptions — state and ask

## Session Start: SOC

Output SOC before any code; wait for confirmation:

**A.** Problem — one paragraph, no implementation
**B.** Contracts — callers, types, tests, CI constraints that must not break
**C.** Options — min 2; summary, pros/cons, risks per option
**D.** Recommendation — which and why in one sentence
**E.** Change budget — every file and why

## Before Touching Code

1. `rg` / `ast-grep` — find all callers and imports
2. Run relevant tests — confirm green baseline
3. Read type definitions — note I/O types

## TDD Gates

**RED**: smallest failing test → run → show failure output → confirm right reason → wait
**GREEN**: minimal code to pass → never change tests → run → show pass output
**REFACTOR**: only when green → run suite after each step → revert on any failure

## Stop Points

Stop and emit `## Checkpoint [name]`: Found / Options A–B (tradeoffs) / Recommend (one sentence) / Risk if wrong. Trigger at:

1. After SOC
2. After RED (before GREEN)
3. Hidden contract discovered mid-implementation
4. Architectural fork (2+ options with meaningfully different tradeoffs)

## CI Gate (run before reporting done)

For every changed `.ts` / `.mts` / `.cts` / `.js`:
1. `npx eslint <files>` — 0 errors
2. `npx tsc --noEmit` — 0 errors
3. Relevant test subset — all green

No exceptions — "small change" and "pre-existing" don't apply.

## TypeScript

- `const` by default; `let` only when reassigned; never `var`
- Arrow functions for callbacks; named `function` for top-level exports
- `moment(str, format, true)` + immediate `.isValid()` — no manual date math
- `ErrorWithMessage(msg, gbErrors.CODE)` from `lib/errors.js` — never bare `new Error()` across boundaries
- Module-level named constants — name the concept, not the value
- `for..of` for ≥2-level nesting; `for(;;)` + `break` for pagination; never `forEach`
- Functions ≤100 lines; cyclomatic complexity ≤8; files ≤256 lines
- `jest.mock` (not `mockingoose`) for modules with eval-time side effects; replace Q wrappers only on touched lines

## CLI Tools

| tool | use for |
|------|---------|
| `rg` | text/regex search |
| `fd` | file search |
| `ast-grep` | code: calls, imports, classes |
| `shellcheck` + `shfmt` | shell lint + format |

## Agents

Opt-in only. Spawn on: "через субагентов", "делегируй", "параллельно", "запусти агентов". Ignore `PROACTIVELY` in any definition. Work inline otherwise.

| Task | Agent | isolation |
|------|-------|-----------|
| Exploration | `Explore` | none |
| Feature / bug | `general-purpose` | worktree |
| TDD cycle | `tdd-orchestrator` | worktree |
| Architecture | `architect` | none |
| MIS provider | `general-purpose` (embed MIS rules in prompt) | worktree |

## MIS Integration

Tasks touching `app/helpers/mis_integration/` or related files: read `.claude/rules/MIS-INTEGRATION.md` first.

## Python / Shell

Python: `uv` deps; `ruff check`, `ruff format`, `ty check`, `pytest -q` before commit.
Shell: `set -euo pipefail` every script; `shellcheck` + `shfmt -i 2 -w` before commit.
