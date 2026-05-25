Follow `CLAUDE.md`. This command narrows execution to GREEN phase only.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: GREEN (Minimal Implementation)

**Precondition:** RED must have been confirmed by the user in this session.
If RED was not confirmed — stop and run `/do-red` first.

**Forbidden in this phase:**
- Modifying the tests written in RED
- Opportunistic refactoring
- Expanding scope beyond making the RED test pass
- Reporting done without a passing test run
- git commit / git push

**Required steps:**

1. Confirm RED approval is present in the conversation.
2. Write the minimum production code change to make the RED test pass.
3. Do not touch test files — if the test fails, fix production code, not the test.
4. Run the same test subset used in RED.
5. Show the full pass output.
6. Stop after GREEN — refactoring requires a separate phase.

**Output format:**

```markdown
## GREEN Result

### Production files changed
- file: path/to/file.ts
  reason: why this change was necessary

### Tests intentionally unchanged
- file: path/to/test.ts

### Command run
```bash
npx jest path/to/test.ts --testNamePattern "..."
```

### Pass output
```text
<paste full output>
```

### Status
GREEN reached. To refactor run `/do-refactor`. To validate run `/do-ci`.
```

**Stop here.**
