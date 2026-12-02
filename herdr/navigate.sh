#!/usr/bin/env bash
# vim-tmux-navigator for herdr, herdr side.
# Bound to ctrl+h/j/k/l in config.toml. If the focused pane runs (n)vim, pass
# the key through so Neovim moves between its own splits (and hands off to
# herdr at the edge, see nvim/lua/config/core/herdr-navigator.lua).
# Otherwise move herdr pane focus.
# Usage: navigate.sh left|down|up|right
set -euo pipefail

herdr="${HERDR_BIN_PATH:-herdr}"
dir="$1"
case "$dir" in
  left) key="ctrl+h" ;;
  down) key="ctrl+j" ;;
  up) key="ctrl+k" ;;
  right) key="ctrl+l" ;;
  *) echo "navigate.sh: unknown direction '$dir'" >&2; exit 2 ;;
esac

info=$("$herdr" pane process-info)
pane=$(jq -r '.result.process_info.pane_id' <<<"$info")
is_vim=$(jq -r '[.result.process_info.foreground_processes[]
  | (.argv0 // .name // "") | split("/") | last
  | test("^g?(view|n?vim?x?)(diff)?$")] | any' <<<"$info")

if [[ "$is_vim" == "true" ]]; then
  "$herdr" pane send-keys "$pane" "$key" >/dev/null
else
  "$herdr" pane focus --direction "$dir" >/dev/null
fi
