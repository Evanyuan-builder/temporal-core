#!/usr/bin/env bash
# user-prompt-submit.sh — inject elapsed-since-session-start into context.
#
# Outputs JSON with additionalContext so the agent sees something like:
#   [temporal-core] session elapsed: 12m 34s
# This is the core "feel time pass" signal at the user-turn level.

command -v jq >/dev/null 2>&1 || exit 0

set -euo pipefail

input=$(cat)
session_id=$(echo "$input" | jq -r '.session_id // empty')

if [[ -z "$session_id" ]]; then
  exit 0
fi

state_dir="${TMPDIR:-/tmp}/temporal-core/$session_id"
start_file="$state_dir/session_start"

# Lazy init if SessionStart hook didn't fire (legacy session).
if [[ ! -f "$start_file" ]]; then
  mkdir -p "$state_dir"
  date +%s > "$start_file"
  date +%s > "$state_dir/last_action"
  exit 0
fi

start=$(cat "$start_file")
now=$(date +%s)
elapsed=$((now - start))

# Update last_action — user just spoke, this is the new reference point.
echo "$now" > "$state_dir/last_action"

format_duration() {
  local secs=$1
  if [[ $secs -lt 60 ]]; then
    echo "${secs}s"
  elif [[ $secs -lt 3600 ]]; then
    echo "$((secs / 60))m $((secs % 60))s"
  elif [[ $secs -lt 86400 ]]; then
    echo "$((secs / 3600))h $((secs % 3600 / 60))m"
  else
    echo "$((secs / 86400))d $((secs % 86400 / 3600))h"
  fi
}

elapsed_human=$(format_duration "$elapsed")

# Emit additionalContext for the agent.
jq -n --arg ctx "[temporal-core] session elapsed: ${elapsed_human}" '{
  hookSpecificOutput: {
    hookEventName: "UserPromptSubmit",
    additionalContext: $ctx
  }
}'
