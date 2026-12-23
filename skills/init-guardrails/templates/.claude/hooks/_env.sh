# Shared setup for Claude Code hook scripts. Source it, don't execute it.
#
# Hooks run in non-interactive shells that don't load the user's profile, so
# the package manager (often installed through nvm) may not be on PATH.

PM_BIN="{{PM_BIN}}"

if ! command -v "$PM_BIN" >/dev/null 2>&1; then
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  # shellcheck disable=SC1091
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
fi

if ! command -v "$PM_BIN" >/dev/null 2>&1; then
  echo "Hook error: $PM_BIN not found on PATH. Install it or enable nvm." >&2
  exit 1
fi

# sha1sum is GNU coreutils; macOS ships shasum.
sha1() { if command -v sha1sum >/dev/null 2>&1; then sha1sum "$@"; else shasum -a 1 "$@"; fi; }

# The working tree to check is the one containing TREE_HINT (a path set by the
# caller from the hook input), not $CLAUDE_PROJECT_DIR: that stays on the
# folder the session was launched in, even after the session moves into a
# worktree (/implement does, with EnterWorktree).
# A tree from another repository is ignored.
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}"
common_dir() { git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null; }
if [ -n "${TREE_HINT:-}" ] && hint_root=$(git -C "$TREE_HINT" rev-parse --show-toplevel 2>/dev/null) &&
  [ "$(common_dir "$hint_root")" = "$(common_dir "$PROJECT_DIR")" ]; then
  PROJECT_DIR="$hint_root"
fi
cd "$PROJECT_DIR" || exit 1
