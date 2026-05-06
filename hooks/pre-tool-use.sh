#!/usr/bin/env bash
# pre-tool-use.sh — inject since-last-action into context.
#
# Fires before every tool call. Computes time since the last recorded
# action (user prompt or previous tool), then updates last_action.
# Skips emission if the gap is trivially small (< 5s) to avoid noise.

command -v jq >/dev/null 2>&1 || exit 0

set -euo pipefail

input=$(cat)
session_id=$(echo "$input" | jq -r '.session_id // empty')

if [[ -z "$session_id" ]]; then
  exit 0
fi

state_dir="${TMPDIR:-/tmp}/temporal-core/$session_id"
last_file="$state_dir/last_action"

if [[ ! -f "$last_file" ]]; then
  mkdir -p "$state_dir"
  date +%s > "$last_file"
  exit 0
fi

last=$(cat "$last_file")
now=$(date +%s)
since_last=$((now - last))

# Update last_action regardless of whether we emit.
echo "$now" > "$last_file"

# Suppress noise: only emit if gap is meaningful.
if [[ $since_last -lt 5 ]]; then
  exit 0
fi

format_duration() {
  local secs=$1
  if [[ $secs -lt 60 ]]; then
    echo "${secs}s"
  elif [[ $secs -lt 3600 ]]; then
    echo "$((secs / 60))m $((secs % 60))s"
  else
    echo "$((secs / 3600))h $((secs % 3600 / 60))m"
  fi
}

since_human=$(format_duration "$since_last")

jq -n --arg ctx "[temporal-core] since last action: ${since_human}" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    additionalContext: $ctx
  }
}'
