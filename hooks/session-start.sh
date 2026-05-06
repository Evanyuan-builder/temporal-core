#!/usr/bin/env bash
# session-start.sh — record session start timestamp.
#
# Reads hook input JSON from stdin, extracts session_id, and writes
# the session start time + initial last_action timestamp so subsequent
# hooks can compute elapsed durations.

# Graceful degradation: if jq is not installed, silently no-op.
command -v jq >/dev/null 2>&1 || exit 0

set -euo pipefail

input=$(cat)
session_id=$(echo "$input" | jq -r '.session_id // empty')

if [[ -z "$session_id" ]]; then
  exit 0
fi

state_dir="${TMPDIR:-/tmp}/temporal-core/$session_id"
mkdir -p "$state_dir"

now=$(date +%s)
echo "$now" > "$state_dir/session_start"
echo "$now" > "$state_dir/last_action"

exit 0
