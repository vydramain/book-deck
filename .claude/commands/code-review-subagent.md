description: Subagent protocol for code-review. Scans one checklist over prepared diff state and posts findings to GitLab.

## Input (all required)

- `checklist_path`: absolute path to assigned `CHECKLIST-*.md` in `dev/ai-tools/tmp/checklists/`
- `project_id`: GitLab `path_with_namespace` (e.g. `booking/desktop-backoffice`)
- `merge_request_iid`: MR IID
- `base_sha`, `head_sha`, `start_sha`: diff refs for thread position anchoring

## Execution Protocol

Read `dev/ai-tools/skills/code-review/SKILL-SUBAGENT.md` and follow it exactly.

Key points:
- Work only with `checklist_path` and `dev/ai-tools/tmp/diff_state_*.md` files.
- Do NOT fetch GitLab data (no reads — only `create_merge_request_thread` writes).
- Do NOT run orchestrator logic or resolve repos/projects.
- After posting a finding, mark the violating block in the corresponding `diff_state_<EXT>.md`
  with `[DO NOT SEE]` immediately.
- Do NOT finish until every checklist item is `[x]`.

## Allowed Tools

Local file operations:
- Read/write: `checklist_path` and `dev/ai-tools/tmp/diff_state_*.md` only.

GitLab MCP (`GitLab-PAT`):
- `create_merge_request_thread` only.

Any other tool call is a protocol violation — abort and return setup error.

## Output

Return:
1. List of posted comments (`rule`, `file`, `line`).
2. Confirmation that all checklist items are `[x]`.
3. List of `[DO NOT SEE]`-marked blocks added to diff_state files.
