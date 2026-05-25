description: GitLab MR code review. Orchestrates multi-agent checklist scan and posts findings to GitLab MR threads.

## Usage

```
/code-review mr <IID> [repository]
/code-review task <DEV-XXX> [repository]
```

## Execution Protocol

### PHASE 1: Setup

1. Read `dev/ai-tools/skills/code-review/repositories.md` — resolve repo name and `project_id`.
2. Read `dev/ai-tools/skills/code-review/SKILL.md` — this is the authoritative protocol. Follow it exactly.
3. Read project-specific config if it exists: `[repo]/ai-tools/code-review/SKILL.md`.

### PHASE 2: State Init (MANDATORY HARD GATE)

Run the Python script to build diff state and copy checklists:

```
python3 dev/ai-tools/script/build_mr_diff_state.py \
  --mr "<MR_URL>" \
  --project-id "<project_id>" \
  --base-sha "<base_sha>" \
  --head-sha "<head_sha>" \
  --start-sha "<start_sha>" \
  --rules "<RULES_LIST>"
```

`RULES_LIST` comes from the project config in `SKILL.md`.

If the script fails — STOP. Do not proceed without valid state files.

Verify before continuing:
- `dev/ai-tools/tmp/diff_state_<EXT>.md` exists for each active file extension in the MR.
- `dev/ai-tools/tmp/checklists/CHECKLIST-*.md` exists for each active checklist.

Load `mr_discussions` via GitLab MCP (`GitLab-PAT`). Mark already-commented lines in
`dev/ai-tools/tmp/diff_state_<EXT>.md` with `[DO NOT SEE]` before spawning subagents.

### PHASE 3: Subagent Review Loop

Run up to 3 iterations. Each iteration:

1. Refresh checklists (checklists-only mode, no `--mr`):
   ```
   python3 dev/ai-tools/script/build_mr_diff_state.py --rules "<RULES_LIST>"
   ```

2. For EACH active checklist in `dev/ai-tools/tmp/checklists/CHECKLIST-*.md`,
   spawn a general-purpose agent sequentially (finish one before starting the next).

   Pass to each agent:
   - The full content of `dev/ai-tools/skills/code-review/SKILL-SUBAGENT.md` as the protocol.
   - `checklist_path`: absolute path to the assigned `CHECKLIST-*.md` in `dev/ai-tools/tmp/checklists/`.
   - `project_id`, `merge_request_iid`, `base_sha`, `head_sha`, `start_sha`.

   The agent must follow SKILL-SUBAGENT.md strictly — no orchestrator logic, no repo resolution,
   no GitLab reads. Only `create_merge_request_thread` writes and local diff_state file updates.

3. If any agent found new issues (`Found_New = True`) — increment iteration, repeat.
   Otherwise — stop.

### PHASE 4: Finalization

Output summary to chat: files reviewed, checklists run, total findings posted.

## Hard Rules

- FORBIDDEN: post GitLab comments from the orchestrator — only subagents post.
- FORBIDDEN: run `git` or arbitrary shell commands beyond the Python script.
- FORBIDDEN: skip state init or proceed if state files are missing.
- FORBIDDEN: replace subagent spawning with free-form inline review.
- MCP server name: `GitLab-PAT`.
- All paths relative to repo root: `dev/ai-tools/`, not `medme/ai-tools/`.
