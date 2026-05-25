Follow `CLAUDE.md`. This command investigates a bug — read-only, no fixes.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: Debug Research

**Use before `/do-soc`** when the bug location or contract is unclear.

**Forbidden in this phase:**
- Modifying any file
- Writing production code or tests
- Starting RED/GREEN
- Proposing a fix before reproducing the bug

**Required steps:**

1. Understand the reported symptom — ask if ambiguous.
2. Locate the failure path: trace callers via `rg` / `ast-grep` from the entry point.
3. Find the contract that is being violated — what was expected vs what happens.
4. Reproduce the bug in the smallest possible context (log output, test run, or trace).
5. Identify the root cause — not just where it manifests, but why.
6. Check if sibling code handles the same case correctly.
7. Note all files involved and what each one contributes to the bug.
8. Stop and report — do not fix.

**Output format:**

```markdown
## Debug Research

### Symptom
What was reported and how it manifests.

### Failure path
- entry: file:line — what triggers the bug
- propagation: file:line → file:line → ...
- failure site: file:line — where the wrong behavior occurs

### Contract violated
What should happen vs what actually happens. Include type/signature references.

### Root cause
One paragraph — why this happens, not just where.

### Reproduction
```bash
<command or test that demonstrates the bug>
```
Output: <paste>

### Files involved
- file: path/to/file.ts
  role: what this file contributes to the bug

### Recommended next step
Run `/do-soc` with this context, or ask user to clarify scope.
```

**Stop here. Do not fix anything.**
