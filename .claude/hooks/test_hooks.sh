#!/usr/bin/env bash
set -euo pipefail

HOOKS_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$HOOKS_DIR/../.." && pwd)"
CLAUDE_DIR="$REPO_ROOT/.claude"

pass=0
fail=0

check() {
  local desc="$1"
  local result="$2"
  if [[ "$result" == "ok" ]]; then
    echo "  PASS: $desc"
    ((pass++)) || true
  else
    echo "  FAIL: $desc — $result"
    ((fail++)) || true
  fi
}

echo "=== Hook infrastructure tests ==="
echo

# 1. settings.json exists and is valid JSON
echo "--- settings.json ---"
if [[ -f "$CLAUDE_DIR/settings.json" ]]; then
  if jq . "$CLAUDE_DIR/settings.json" > /dev/null 2>&1; then
    check "settings.json is valid JSON" "ok"
  else
    check "settings.json is valid JSON" "invalid JSON"
  fi
else
  check "settings.json exists" "file not found: $CLAUDE_DIR/settings.json"
fi

# 2. CLAUDE.md exists and is within line limit
echo "--- CLAUDE.md ---"
if [[ -f "$REPO_ROOT/CLAUDE.md" ]]; then
  line_count=$(wc -l < "$REPO_ROOT/CLAUDE.md")
  if [[ "$line_count" -le 150 ]]; then
    check "CLAUDE.md ≤150 lines ($line_count)" "ok"
  else
    check "CLAUDE.md ≤150 lines" "too long: $line_count lines"
  fi
else
  check "CLAUDE.md exists" "file not found: $REPO_ROOT/CLAUDE.md"
fi

# 3. Hook scripts exist
echo "--- hook scripts ---"
for script in guard-dangerous-bash.sh remind-write-protocol.sh; do
  if [[ -f "$HOOKS_DIR/$script" ]]; then
    check "$script exists" "ok"
  else
    check "$script exists" "file not found"
  fi
done

# 4. Hook scripts pass shellcheck
echo "--- shellcheck ---"
for script in guard-dangerous-bash.sh remind-write-protocol.sh; do
  if [[ -f "$HOOKS_DIR/$script" ]]; then
    if shellcheck "$HOOKS_DIR/$script" > /dev/null 2>&1; then
      check "shellcheck $script" "ok"
    else
      check "shellcheck $script" "shellcheck errors"
    fi
  else
    check "shellcheck $script (skipped — file missing)" "file not found"
  fi
done

# 5. guard-dangerous-bash.sh blocks force push (exit 2)
echo "--- guard blocks dangerous commands ---"
if [[ -f "$HOOKS_DIR/guard-dangerous-bash.sh" ]]; then
  for cmd in \
    'git push --force' \
    'git push -f origin main' \
    'git reset --hard HEAD~1' \
    'git clean -fd' \
    'rm -rf /tmp/test'
  do
    payload="{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"$cmd\"}}"
    exit_code=0
    echo "$payload" | bash "$HOOKS_DIR/guard-dangerous-bash.sh" > /dev/null 2>&1 || exit_code=$?
    if [[ "$exit_code" -eq 2 ]]; then
      check "blocks: $cmd" "ok"
    else
      check "blocks: $cmd" "expected exit 2, got $exit_code"
    fi
  done

  # 6. guard allows normal commands (exit 0)
  echo "--- guard allows safe commands ---"
  for cmd in \
    'git status' \
    'git diff' \
    'git log --oneline -5' \
    'pytest -q'
  do
    payload="{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"$cmd\"}}"
    exit_code=0
    echo "$payload" | bash "$HOOKS_DIR/guard-dangerous-bash.sh" > /dev/null 2>&1 || exit_code=$?
    if [[ "$exit_code" -eq 0 ]]; then
      check "allows: $cmd" "ok"
    else
      check "allows: $cmd" "expected exit 0, got $exit_code"
    fi
  done
else
  check "guard functional tests (skipped — file missing)" "file not found"
fi

# 7. remind-write-protocol.sh exits 0 and prints output
echo "--- remind-write-protocol output ---"
if [[ -f "$HOOKS_DIR/remind-write-protocol.sh" ]]; then
  payload='{"tool_name":"Write","tool_input":{"file_path":"/tmp/x.py"}}'
  output=$(echo "$payload" | bash "$HOOKS_DIR/remind-write-protocol.sh" 2>&1) || true
  exit_code=0
  echo "$payload" | bash "$HOOKS_DIR/remind-write-protocol.sh" > /dev/null 2>&1 || exit_code=$?
  if [[ "$exit_code" -eq 0 ]]; then
    check "remind exits 0" "ok"
  else
    check "remind exits 0" "exited $exit_code"
  fi
  if [[ -n "$output" ]]; then
    check "remind outputs text" "ok"
  else
    check "remind outputs text" "no output"
  fi
else
  check "remind functional tests (skipped — file missing)" "file not found"
fi

# 8. No duplication with STANDARDS.md (no identical lines >40 chars)
echo "--- no duplication with STANDARDS.md ---"
if [[ -f "$REPO_ROOT/CLAUDE.md" ]] && [[ -f "$CLAUDE_DIR/rules/STANDARDS.md" ]]; then
  dupes=$(comm -12 \
    <(grep -v '^#\|^$\|^-\|^ ' "$REPO_ROOT/CLAUDE.md" | sort) \
    <(grep -v '^#\|^$\|^-\|^ ' "$CLAUDE_DIR/rules/STANDARDS.md" | sort) \
    | awk 'length > 40')
  if [[ -z "$dupes" ]]; then
    check "CLAUDE.md has no duplicate content from STANDARDS.md" "ok"
  else
    check "CLAUDE.md has no duplicate content from STANDARDS.md" "duplicates found"
  fi
else
  check "duplication check (skipped — files missing)" "files not found"
fi

echo
echo "=== Results: $pass passed, $fail failed ==="
[[ "$fail" -eq 0 ]]
