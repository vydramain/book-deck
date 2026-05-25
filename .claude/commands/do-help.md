List all available project slash commands with their purpose and usage chain.
Do not modify any files. Do not run any tools. Just output the reference below.

---

## Project Slash Commands

### Investigation (before writing code)

| Command | When to use |
|---------|-------------|
| `/do-debug` | Bug location unclear — trace root cause before SOC |
| `/do-mis-research` | Task touches `app/helpers/mis_integration/**` — research patterns before SOC |
| `/do-soc` | Every task — understand problem, find contracts, produce options, get approval |

### TDD Cycle

| Command | When to use |
|---------|-------------|
| `/do-red` | After SOC confirmed — write smallest failing test, show failure, wait for approval |
| `/do-green` | After RED confirmed — minimal production change to make test pass |
| `/do-refactor` | After GREEN — structural cleanup without behavior change |

### Delivery

| Command | When to use |
|---------|-------------|
| `/do-ci` | Before reporting done — ESLint + tsc + tests, blocks on any failure |
| `/do-review` | Review current diff for issues — read-only, no fixes |
| `/do-rereview` | After fixes to previous review — verify findings closed + full re-review |

---

## Typical chains

**New feature or bug fix:**
```
/do-soc → confirm → /do-red → confirm → /do-green → /do-refactor → /do-ci → /do-review
```

**MIS provider task:**
```
/do-mis-research → /do-soc → confirm → /do-red → confirm → /do-green → /do-ci → /do-review
```

**Bug with unclear location:**
```
/do-debug → /do-soc → confirm → /do-red → confirm → /do-green → /do-ci
```

**Re-review after fixes:**
```
/do-rereview  (paste Activity with previous findings)
```

---

## Rules all commands follow

- `CLAUDE.md` is the source of truth — commands narrow it, never override it.
- No git write operations. `git push` forbidden unconditionally.
- No agents without explicit user request.
- No code before SOC confirmed + RED confirmed failing.
