Follow `CLAUDE.md`. This command runs re-review after fixes — read-only, no file changes.
Do not override root rules. Do not run git write operations. Do not use agents unless the user explicitly requested agents.

## Phase: Re-Review After Fixes

**Input expected from user:**
```
Repository: <name>
Base branch: <branch>
Current branch / MR: <branch or MR>
Activity: <paste previous review discussion>
Optional focus: <files/modules>
```

Missing inputs: do not stop — infer from repo where possible, note what is missing.
If Activity is absent: skip Part 1, still run Part 2.

**Forbidden:**
- Modifying any file (production, tests, config)
- Formatting, refactoring, patching
- `git add` / `git commit` / `git push`
- Spawning agents without explicit user request
- Reporting findings without file:line evidence

**Allowed:**
- Read files, diff, Activity
- `git diff`, `git log`, `git show`, `git status` (read-only)
- `rg`, `fd`, `ast-grep`
- Running tests/lints only to verify a specific claim, not as a mandatory CI gate

---

## Algorithm

### Step 1 — Establish context
- Get diff between base and current branch.
- Identify changed files and tech stack.
- If diff touches `app/helpers/mis_integration/**` → read `.claude/rules/MIS-INTEGRATION.md` and apply its full checklist.

### Step 2 — Extract previous findings (Part 1)
From Activity, isolate the reviewer's own technical claims only.
Exclude: others' responses, unrelated discussion, resolved nits, non-technical reactions.

Normalize each finding:
```
Finding #N: <short technical claim>
Expected fix: <what should have changed>
Affected area: <file/module if known>
```

### Step 3 — Verify each finding
For each: check the diff, check neighboring code, decide:
- `Исправлено` — root cause gone, no new risk introduced
- `Исправлено частично / можно доработать` — symptom fixed but root cause, fragility, or missing edge case remains
- `Не исправлено` — no meaningful change

Do NOT mark `Исправлено` if: only one case was handled, important edge case untested, local contract violated, fix masks the problem.

### Step 4 — Full re-review of changed code
Check all changed lines and their neighbors for:
- Correctness, data loss, security, contract breaks
- Q wrappers (`findOneQ`, `saveQ`) in changed lines → `major`
- `moment` without strict mode (`moment(str, fmt, true)`) → `major`
- `new Error()` across module boundaries → `major`
- MIS ID fields used without `> 0` guard → `major`
- Async race conditions, unhandled error paths
- STANDARDS.md violations (≤100 lines/fn, complexity ≤8, ≤5 positional params)
- Duplication, weak decomposition, unnecessary queries
- Naming, style, readability

No fabricated findings. Every finding requires code evidence.

---

## Severity

| Level | Examples |
|-------|---------|
| `critical` | correctness bug, data loss, security, API/DB contract break |
| `major` | Q wrappers in diff, non-strict moment, bare `new Error()` across boundary, MIS ID without guard, async race, unhandled error path |
| `minor` | STANDARDS violations, weak decomposition, duplication, unnecessary allocation |
| `nit` | naming, local style, comment clarity |

---

## Output format

```markdown
# 0. Review context
- Repository: `<name or unknown>`
- Base branch: `<branch or inferred/unknown>`
- Current branch / MR: `<branch or inferred/unknown>`
- Changed files checked: <N>
- Activity provided: yes / no
- MIS rules applied: yes / no
- Missing inputs: <list or none>

# 1. Проверка прошлых замечаний
<!-- If Activity absent: "Проверка заблокирована: Activity не передан." -->

## 1.1 Замечание: <краткая формулировка>
- Статус: Исправлено | Исправлено частично / можно доработать | Не исправлено
- Где проверено: `<file>:<lines>`
- Почему: ...
- Что можно улучшить: ...

# 2. Повторный review

## 2.1 <Короткий заголовок>
- Severity: critical | major | minor | nit
- Файл: `<path>`
- Строки: `<start-end>` или `<start-end> (approx)`
- Комментарий: ...
- Рекомендация: ...

# 3. Итог
- Закрыто прошлых замечаний: <N>/<M>
- Частично закрыто: <N>
- Не закрыто: <N>
- Новых замечаний: <N> (`critical`: <n>, `major`: <n>, `minor`: <n>, `nit`: <n>)
- Основные риски после текущих правок:
  - ...
- Verdict: APPROVE | REQUEST CHANGES | BLOCKED
```

If no new findings: write `Новых замечаний не найдено.` — only if review was actually performed.

**Stop here. Do not fix anything.**
