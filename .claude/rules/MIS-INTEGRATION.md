# MIS Integration Rules

Domain-specific rules for `app/helpers/mis_integration/`. Read before any MIS task.

## Pre-write checklist

1. ID fields: default `0`, guard `if (this.fieldId <= 0) return error` before every API call
2. `pingMis`: skip lookup when ID is 0; return `false` with clear reason
3. Dates: `moment(str, 'DD.MM.YYYY', true)` + `.isValid()` immediately; handle `24:00` edge case first
4. Timezone: `moment(date).utcOffset(offset, true)` — no manual regex math
5. Magic values: named module-level constants (`HTTP_TOO_MANY_REQUESTS`, not `429`)
6. Errors: `ErrorWithMessage(msg, gbErrors.CODE)` — add code to `lib/errors.js`

## Review checklist

**Correctness**
- [ ] ID fields guarded `> 0` before every API call
- [ ] `pingMis` skips ID lookup when `=== 0`; returns `false` explicitly
- [ ] Dates: strict parse + `.isValid()` check + `24:00` handling
- [ ] Paginated fetches: `data.length === 0` guard
- [ ] `cancelAppointment` no-op when `confirmExtraId` absent

**Error handling**
- [ ] No bare `new Error()` across module boundary
- [ ] `try/catch` distinguishes APIError from network errors
- [ ] All CRUD error paths return `{ success: false, errorMessage: ... }`

**Tests**
- [ ] Contract tests on adapter `setData()` present and not deleted
- [ ] `jest.mock` (not mockingoose) when module has eval-time side effects or Q wrappers
- [ ] `pingMis` tests: "ID configured + found" and "ID = 0 / not found"
- [ ] Cancel/confirm: "no confirmExtraId" no-op path
- [ ] Date adapters: valid, invalid format, 24:00, timezone offset

## Anti-patterns

| Anti-pattern | Correct |
|---|---|
| `throw new Error(msg)` across boundary | `throw new ErrorWithMessage(msg, gbErrors.CODE)` |
| `r.id === this.cancelReasonId` when ID may be 0 | `this.cancelReasonId > 0 && r.id === this.cancelReasonId` |
| Manual date split | `moment(date, 'DD.MM.YYYY', true)` |
| Manual timezone regex math | `moment(date).utcOffset(offset, true)` |
| `Record<string, any>` for HTTP options | `CoreOptions & { method: string; url: string }` |
| `response.status === 429` inline | `response.status === HTTP_TOO_MANY_REQUESTS` |
| Two imports from same file | Merge into one `import { A, B } from './x'` |
| Removing adapter getter/setter tests | Keep — TDD contracts, not redundant assertions |
