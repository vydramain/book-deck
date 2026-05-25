Follow `CLAUDE.md`. This command narrows execution to SOC phase only.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: SOC (Statement of Contracts)

**Forbidden in this phase:**
- Modifying any file
- Writing production code
- Writing tests
- Starting RED/GREEN
- Proceeding without explicit user confirmation

**Required steps:**

1. Read `CLAUDE.md` and `.claude/rules/MIS-INTEGRATION.md` if the task touches `app/helpers/mis_integration/`.
2. Understand the task from context — do not assume; ask if ambiguous.
3. Find all callers and imports of the target using `rg` / `ast-grep`.
4. Find sibling implementations — note established patterns.
5. Read relevant type definitions — note what flows in and out.
6. Run relevant tests to confirm green baseline (read-only; report results, do not fix).
7. Identify contracts that must not break: public signatures, API shapes, DB fields, shared fixtures, CI gates.
8. Form the SOC and stop.

**Output format:**

```markdown
## SOC

### A. Problem
One paragraph. What the task is — no implementation details.

### B. Contracts
Callers, types, tests, CI constraints that must not break.
Include file:line references.

### C. Options
At least 2 options for non-trivial tasks.
For each: summary, pros, cons, risks.

### D. Recommendation
Which option and one-sentence reason.

### E. Change budget
- file: path/to/file.ts
  reason: why this file must change
  lines: approximate range if known

### F. Required confirmation
Reply with explicit approval before RED or any code work starts.
```

**Stop here. Wait for user confirmation.**
