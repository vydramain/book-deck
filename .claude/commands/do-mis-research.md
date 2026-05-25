Follow `CLAUDE.md` and `.claude/rules/MIS-INTEGRATION.md`. This command runs MIS research before SOC or implementation.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: MIS Research

**Applies to:** `app/helpers/mis_integration/**`, MIS providers, MIS controllers, schedule/business sync, appointment CRUD, provider tests.

**Forbidden in this phase:**
- Modifying any file
- Writing production code or tests
- Starting RED/GREEN/SOC
- Inferring API behavior without checking sibling implementations

**Required steps:**

1. Read `.claude/rules/MIS-INTEGRATION.md` — apply all rules before analysis.
2. Find sibling MIS providers: `rg/ast-grep` in `app/helpers/mis_integration/`.
3. Find existing tests for the target provider and siblings.
4. Identify business/schedule sync boundaries — what triggers syncs, what is idempotent.
5. Identify CRUD contracts — return shapes, error paths.
6. Identify ID guard patterns: where `> 0` checks exist and where they are missing.
7. Identify date parsing patterns: `moment(str, format, true)` + `.isValid()` + `24:00` handling.
8. Identify pagination patterns: `data.length === 0` guards, loop structure.
9. Form the research report and stop.

**Output format:**

```markdown
## MIS Research

### Target area
What was investigated and why.

### Existing sibling patterns
- file: path/to/sibling.ts
  pattern: what pattern this sibling establishes (ID guard, date parse, pagination, etc.)

### Contracts found
- Contract description with file:line references.

### Required edge cases
- ID = 0 guard locations
- Date: invalid format, 24:00, timezone offset
- Pagination: empty-page guard
- cancelAppointment: no-op when confirmExtraId absent

### Risks
- What could break if edge cases are missed.

### Recommended implementation path
One paragraph — which sibling to follow as model, what to watch out for.

### Files likely to change
- file: path/to/file.ts
  reason: why
```

**Stop here. Do not write any code.**
