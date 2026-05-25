Follow `CLAUDE.md`. This command runs the mandatory local CI gate before reporting done.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: CI Gate

**Forbidden:**
- Reporting "done" while any gate is failing
- Treating "pre-existing" errors as exemptions without explicit user approval
- Hiding or truncating output

**Required steps:**

1. Find all changed `.js`, `.ts`, `.mts`, `.cts` files in the current session.
2. Run ESLint on changed files: `npx eslint <files>` — must be 0 errors.
3. Run TypeScript check: `npx tsc --noEmit` — must be 0 errors.
   Note: if `tsc` is known to crash with a pre-existing TS bug (see memory), use `jest` only and document it.
4. Run the relevant test subset — all must pass.
5. If shell scripts were changed: run `shellcheck <files>` and `shfmt -i 2 -w <files>`.
6. If Python files were changed: run `ruff check`, `ruff format`, `ty check`, `pytest -q`.
7. Report each gate separately with its full output.

**Output format:**

```markdown
## CI Gate

### Changed files
- path/to/file.ts
- ...

### ESLint
```bash
npx eslint path/to/file.ts
```
Result: PASS / FAIL
Output: <paste>

### TypeScript
```bash
npx tsc --noEmit
```
Result: PASS / FAIL
Output: <paste>

### Tests
```bash
npx jest path/to/test.ts
```
Result: PASS / FAIL
Output: <paste>

### Final status
DONE / BLOCKED

### If BLOCKED
- gate: ESLint / TypeScript / Tests
- failure: <exact error>
- required fix: <what must be resolved before done>
```

**Do not report DONE while any gate shows FAIL.**
