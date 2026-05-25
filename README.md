# book-deck

Claude Code configuration deck for large TypeScript/Node.js projects.

Provides a `CLAUDE.md` ruleset, slash-command workflow, custom agents, and safety hooks that enforce disciplined development practices: SOC alignment before coding, TDD gates (RED → GREEN → REFACTOR), CI gate before done, and a mandatory code review step.

---

## What's inside

```
CLAUDE.md                        # Root ruleset — highest authority
.claude/
  rules/
    MIS-INTEGRATION.md           # Domain rules for MIS integration layer
  commands/                      # Slash commands
    do-help.md                   # List all commands and chains
    do-soc.md                    # SOC: problem analysis + contracts + options
    do-debug.md                  # Bug investigation (read-only)
    do-mis-research.md           # MIS layer research before SOC
    do-red.md                    # TDD RED: write smallest failing test
    do-green.md                  # TDD GREEN: minimal code to pass
    do-refactor.md               # TDD REFACTOR: cleanup while green
    do-ci.md                     # CI gate: ESLint + tsc + tests
    do-review.md                 # Code review (read-only, no fixes)
    do-rereview.md               # Re-review after fixes
    code-review.md               # GitLab MR review orchestrator
    code-review-subagent.md      # MR review subagent protocol
  agents/
    architect.md                 # Architecture specialist (opt-in, Opus)
    tdd-orchestrator.md          # TDD cycle orchestrator (opt-in, Opus)
  skills/
    architecture-decision-records/
    brainstorm/
    design/
    estimation/
    git-commit-message/
    handover/
    implement/
    index-repo/                  # Repository index for token reduction
    index-repo-py/
    pr-describe/
    solution-architect/
    spec/ & specify/
  hooks/
    guard-dangerous-bash.sh      # Blocks destructive git/rm operations
```

---

## Workflow

### Typical feature or bug fix

```
/do-soc → confirm → /do-red → confirm → /do-green → /do-refactor → /do-ci → /do-review
```

### MIS integration task

```
/do-mis-research → /do-soc → confirm → /do-red → confirm → /do-green → /do-ci → /do-review
```

### Bug with unclear location

```
/do-debug → /do-soc → confirm → /do-red → confirm → /do-green → /do-ci
```

### Re-review after fixes

```
/do-rereview  (paste Activity with previous findings)
```

---

## Key rules (summary)

- **No production code** before SOC confirmed + RED confirmed failing.
- **No test changes in GREEN** — tests are locked once RED is confirmed.
- **No `any` / `unknown` / `object`** — concrete named interfaces only.
- **No `new Error()` across boundaries** — use `ErrorWithMessage(msg, code)` from `lib/errors.js`.
- **No magic numbers/strings inline** — named module-level constants only.
- **No suppression comments** (`eslint-disable`, `@ts-ignore`, etc.) — fix the root cause.
- **No `git push`** — unconditionally forbidden inside Claude sessions.
- CI gate runs `npx eslint`, `npx tsc --noEmit`, and the relevant test subset before every "done".

Full rules: [`CLAUDE.md`](./CLAUDE.md) and [`.claude/rules/MIS-INTEGRATION.md`](./.claude/rules/MIS-INTEGRATION.md).

---

## Safety hook

`.claude/hooks/guard-dangerous-bash.sh` intercepts `PreToolUse` events and blocks:

- `git push --force` / `git push -f`
- `git reset --hard`
- `git clean -fdxX`
- `git branch -D`
- `rm -rf` / `rm -f`

Blocked commands require explicit user confirmation in chat before they run.

---

## Agents (opt-in only)

Agents are never spawned automatically. Trigger phrases: `"через субагентов"`, `"делегируй"`, `"параллельно"`, `"запусти агентов"`.

| Agent | Use case | Model |
|-------|----------|-------|
| `architect` | Architecture review and design decisions | Opus |
| `tdd-orchestrator` | Full TDD cycle coordination | Opus |

---

## Installation

Copy `.claude/` and `CLAUDE.md` into your project root. Adjust `rules/MIS-INTEGRATION.md` or replace it with your own domain rules. Update `settings.local.json` to match your project's allowed commands.
