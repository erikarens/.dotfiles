#!/usr/bin/env bash
# Open a new tab in the focused herdr workspace and start Claude Code in it,
# registered as a herdr agent (shows up in the sidebar agent list).
# Bound to prefix+a in config.toml.
set -euo pipefail

herdr="${HERDR_BIN_PATH:-herdr}"

pane_id=$("$herdr" tab create --focus --label claude | jq -r '.result.root_pane.pane_id')

if [[ -z "$pane_id" || "$pane_id" == "null" ]]; then
  echo "new-agent-tab: could not read pane id from 'herdr tab create'" >&2
  exit 1
fi

# Claude waiting on a startup prompt (e.g. folder trust) is reported as
# agent_not_ready; the agent is running and waiting for you, so that's fine.
if ! out=$("$herdr" agent start claude --kind claude --pane "$pane_id" 2>&1); then
  if [[ "$out" == *agent_not_ready* ]]; then
    exit 0
  fi
  echo "$out" >&2
  exit 1
fi
