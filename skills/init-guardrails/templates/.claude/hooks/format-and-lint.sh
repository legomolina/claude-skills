#!/usr/bin/env bash
# PostToolUse hook (Edit|Write|MultiEdit): format and lint the file Claude just
# edited. Auto-fixable problems are fixed silently; anything left is reported
# back to Claude (exit 2) so it fixes it before moving on.
#
# The formatters and linters themselves are the project's own (installed by
# hand, see the init-guardrails linters reference); this hook only runs them
# on one file. Each command takes the file as its last argument, fixes what it
# can in place, and exits non-zero when problems remain.

set -uo pipefail

input=$(cat)
file=$(jq -r '.tool_input.file_path // .tool_response.filePath // empty' <<<"$input")
# Check the file in the working tree it belongs to.
TREE_HINT=$(dirname "${file:-.}")

# shellcheck source=_env.sh
. "$(dirname "$0")/_env.sh"

[ -n "$file" ] && [ -f "$file" ] || exit 0

# Only files inside this project, excluding generated and vendored paths.
case "$file" in
  "$PROJECT_DIR"/*) rel="${file#"$PROJECT_DIR"/}" ;;
  *) exit 0 ;;
esac
case "$rel" in
  {{IGNORED_PATHS}}) exit 0 ;;
esac

report() {
  {
    echo "$1 found problems in $rel that could not be fixed automatically:"
    echo "$2" | tail -n 40
  } >&2
  exit 2
}

# run <name> <command...>: runs the command on the file, reports on failure.
run() {
  local name="$1"
  shift
  local out
  if ! out=$("$@" "$file" 2>&1); then
    report "$name" "$out"
  fi
}

# Formatter for every file it understands (it must skip unknown files itself).
{{FORMAT_LINE}}

# Linters, by extension.
case "$rel" in
{{LINT_CASES}}
esac

exit 0
