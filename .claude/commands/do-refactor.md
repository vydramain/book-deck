Follow `CLAUDE.md`. This command narrows execution to REFACTOR phase only.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: REFACTOR (Structure Only)

**Precondition:** Tests must be green before this phase starts.
Run the relevant test subset now to confirm — if any fail, stop and fix in GREEN first.

**Forbidden in this phase:**
- Changing observable behavior
- Modifying tests unless behavior is intentionally changing (requires explicit discussion)
- Expanding scope to unrelated code
- git commit / git push

**Required steps:**

1. Run the relevant test subset — confirm green before touching anything.
2. Make one structural improvement at a time: extract, rename, simplify, deduplicate.
3. After each meaningful change, run the same test subset.
4. If tests fail after any step — revert that step immediately; do not patch tests.
5. Continue until the refactor goal is reached or tests cannot stay green.

**Output format:**

```markdown
## REFACTOR Result

### Refactor goal
What structural problem was addressed.

### Files changed
- file: path/to/file.ts
  reason: what was improved

### Behavior changes
None. / <describe if any, with justification>

### Commands run
```bash
npx jest path/to/test.ts
```

### Result
All tests pass. / Partial — stopped at: <reason>.
```

**Stop here.**
