Follow `CLAUDE.md`. This command narrows execution to RED phase only.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: RED (Failing Test)

**Precondition:** SOC must have been confirmed by the user in this session.
If SOC was not confirmed — stop and run `/do-soc` first.

**Forbidden in this phase:**
- Modifying production code
- Fixing the test to pass
- Modifying unrelated tests
- Proceeding to GREEN without explicit user confirmation

**Required steps:**

1. Confirm SOC approval is present in the conversation.
2. Write the smallest possible failing test that captures exactly one new behavior.
3. Do not modify existing tests.
4. Run only the relevant test subset (not the full suite unless required).
5. Show the full failure output.
6. Explain why this failure is the correct one — wrong failure = wrong test.
7. Stop and wait for confirmation before GREEN.

**Output format:**

```markdown
## RED Result

### Test added
- file: path/to/test.ts
- describe/it: "exact test description"

### Command run
```bash
npx jest path/to/test.ts --testNamePattern "..."
```

### Failure output
```text
<paste full output>
```

### Why this is the right failure
Explanation — connects failure message to the intended contract.

### Required confirmation
Confirm RED is the right failure before GREEN implementation starts.
```

**Stop here. Wait for user confirmation.**
