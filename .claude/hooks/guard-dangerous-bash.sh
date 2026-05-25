#!/usr/bin/env bash
# Blocks destructive shell operations before they run.
# Receives PreToolUse event JSON on stdin; exits 2 to block, 0 to allow.
set -euo pipefail

input=$(cat)

command=$(echo "$input" | jq -r '
  if .tool_input.command then .tool_input.command
  elif .input.command then .input.command
  else ""
  end' 2>/dev/null || echo "")

if [[ -z "$command" ]]; then
  exit 0
fi

dangerous_patterns=(
  'git[[:space:]]+push[[:space:]].*--force'
  'git[[:space:]]+push[[:space:]].*[[:space:]]-f([[:space:]]|$)'
  'git[[:space:]]+reset[[:space:]].*--hard'
  'git[[:space:]]+clean[[:space:]].*-[fdxX]'
  'git[[:space:]]+branch[[:space:]]+-D[[:space:]]'
  'rm[[:space:]]+-[rR]f'
  'rm[[:space:]]+-f[rR]'
)

for pattern in "${dangerous_patterns[@]}"; do
  if echo "$command" | grep -qE "$pattern"; then
    echo "BLOCKED: Destructive operation requires explicit user confirmation."
    echo "Command: $command"
    echo "Confirm in chat before running this. See .claude/rules/40-ci-and-safety.md"
    exit 2
  fi
done

exit 0
