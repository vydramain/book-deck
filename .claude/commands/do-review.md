Follow `CLAUDE.md`. This command runs a review of current changes — read-only, no fixes.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: Review

**Forbidden in this phase:**
- Modifying any file
- Fixing found issues
- Rewriting or refactoring code
- Posting vague comments without file:line references

**Required steps:**

1. Examine the current diff (staged + unstaged, or specified files).
2. Check compliance with `CLAUDE.md` rules.
3. Check contracts: public signatures, API shapes, DB fields, shared fixtures.
4. Check TDD compliance: is RED confirmed? Were tests changed in GREEN?
5. Check TypeScript rules: no `any`/`unknown`/`object`, correct error types, named constants.
6. Check for hidden behavior changes in refactor commits.
7. Categorize every finding by severity with exact file:line references.

**Severity definitions:**
- **Critical** — breaks contracts, introduces security issues, violates a hard prohibition from `CLAUDE.md`
- **Major** — incorrect behavior, missing guard, wrong error type, test regression
- **Minor** — style, naming, missing constant, readability

**Output format:**

```markdown
## Review

### Critical
- file:line
  issue: what is wrong
  why it matters: contract / rule it violates
  required fix: exact change needed

### Major
- file:line
  issue: ...
  why it matters: ...
  required fix: ...

### Minor
- file:line
  issue: ...

### No issue
- file: path/to/file — reason it was checked

### Verdict
APPROVE / REQUEST CHANGES
```

**Stop here. Do not fix anything.**
