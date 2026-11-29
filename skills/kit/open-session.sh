#!/bin/sh
# open-session.sh "<tab title>" "<first prompt>" [same|work|personal] [model]
#
# Opens a new, visible Claude session in the current folder. With two arguments it uses the
# same account as the session that runs this script. A third argument names an account
# outright, for when Sid asks for a session on the other one: "work" is the default folder
# (~/.claude), and "personal" is ~/.claude-personal, the folder behind `claude-personal`.
# "same" keeps this session's account, for when only a model is given.
#
# Without a model, the session gets the model any `claude` started in this folder gets, which
# is Sid's choice in .claude/settings.local.json. A fourth argument passes --model, for when
# Sid names a model for this one session.
#
# It exists because building this command by hand broke:
# Orca's account folders live under "Application Support", and an unquoted path with a
# space stops the new tab before Claude starts.
#
# In Orca it opens a terminal tab, prints Orca's JSON result, and adds the new tab's line to
# .kit/sessions.md with this session as its lead. Anywhere else it prints the command for
# Sid to paste into a new terminal.
#
# The command uses `env`, which runs the real claude binary directly. That skips Orca's
# `claude` shell function, which would otherwise pick Orca's currently selected account.
# When this session has no CLAUDE_CONFIG_DIR (the default account), the variable is removed
# rather than set to ~/.claude, because the default account keeps its login state in
# ~/.claude.json and setting the folder explicitly would point Claude somewhere else.

set -eu
usage="usage: open-session.sh <title> <prompt> [same|work|personal] [model]"
title="${1:?$usage}"
prompt="${2:?$usage}"

# An empty folder means the default account: CLAUDE_CONFIG_DIR is removed, not set.
case "${3:-same}" in
  same) folder="${CLAUDE_CONFIG_DIR:-}" ;;
  work|claude) folder="" ;;
  personal|claude2|claude-personal) folder="$HOME/.claude-personal" ;;
  *) echo "unknown account: $3 (use same, work or personal)" >&2; exit 2 ;;
esac

quote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

model=""
if [ -n "${4:-}" ]; then model="--model $(quote "$4") "; fi

if [ -n "$folder" ]; then
  cmd="env CLAUDE_CONFIG_DIR=$(quote "$folder") claude $model$(quote "$prompt")"
else
  cmd="env -u CLAUDE_CONFIG_DIR claude $model$(quote "$prompt")"
fi

if [ -n "${ORCA_TERMINAL_HANDLE:-}" ] && command -v orca >/dev/null 2>&1; then
  # Orca prints its JSON errors on stdout too, so print what came back before exiting on one.
  status=0
  out=$(orca terminal create --title "$title" --command "$cmd" --json) || status=$?
  printf '%s\n' "$out"
  [ "$status" -eq 0 ] || exit "$status"
  # The tab that opens another is its lead, so .kit/sessions.md is right from the start.
  # The path result.terminal.handle is the one Orca 1.4.271's own text output reads
  # (cli/terminals/terminal-format.js); with --json it prints the whole response.
  handle=$(printf '%s' "$out" | python3 -c 'import json,sys; print(json.load(sys.stdin)["result"]["terminal"]["handle"])' 2>/dev/null || true)
  # The lead's name comes from its own line in the map. A tab with no line (main, when Sid
  # opened it by hand and it never listed itself) is named by its handle alone.
  lead=$(awk -F' [|] ' -v h="$ORCA_TERMINAL_HANDLE" '$2 == h { print $1 " (" h ")"; exit }' .kit/sessions.md 2>/dev/null || true)
  # An if, and `|| true` on the write: once the tab exists, nothing here may make the script
  # exit 1, or a session may rerun it and open a second tab.
  if [ -n "$handle" ]; then
    mkdir -p .kit && printf '%s | %s | lead: %s | %s | opened %s\n' \
      "$title" "$handle" "${lead:-$ORCA_TERMINAL_HANDLE}" "$title" "$(date +%Y-%m-%d)" >> .kit/sessions.md || true
  fi
else
  printf '%s\n' "$cmd"
fi
