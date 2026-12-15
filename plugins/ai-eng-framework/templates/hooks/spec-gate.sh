#!/usr/bin/env bash
# Spec gate (opt-in, strict spec-first mode) — PreToolUse hook for
# Edit|Write|NotebookEdit.
#
# Blocks edits to source files while specs/ contains no approved spec
# (a file with a line starting "Status: APPROVED"). This backs the
# implement-feature precondition with a hook instead of an instruction alone.
#
# Install: copy to <project>/.claude/hooks/spec-gate.sh (chmod +x) and merge
# the PreToolUse hook from settings.example.json into <project>/.claude/settings.json.
# Escape hatch for genuinely trivial changes: SKIP_SPEC_GATE=1 claude
#
# Limitations — read before relying on it:
# - Coarse: it checks that *some* approved spec exists, not that the edit
#   belongs to it. One approved spec opens the gate for every later feature.
# - It only sees the Edit/Write/NotebookEdit tools. Files written through Bash
#   (sed -i, echo >, scripts) bypass it. The real enforcement is CI + branch
#   protection; this hook is an early, local guard rail.
# - Right-size per project by adjusting SOURCE_PATTERN, or do not install the
#   hook at all and rely on CI gates only.
#
# Trust anchor: this hook only READS the APPROVED line. What makes the line
# trustworthy is CODEOWNERS on specs/ + the spec-approval-guard CI job
# (see templates/ci/) — without those, anyone can set it.

set -euo pipefail

[ "${SKIP_SPEC_GATE:-0}" = "1" ] && exit 0

# Paths considered "implementation", relative to the project root (adjust per project).
SOURCE_PATTERN='^(src|app|lib|server|api)/'

# Resolve everything against the project root, not the hook's cwd (Claude may
# have cd'd elsewhere). CLAUDE_PROJECT_DIR is set by Claude Code for hooks.
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$PROJECT_DIR"
PROJECT_DIR_REAL=$(pwd -P)

INPUT=$(cat)

# Extract tool_input.file_path / notebook_path. Prefer jq; fall back to sed.
if command -v jq >/dev/null 2>&1; then
  FILE_PATH=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')
else
  # Portable (BSD/GNU) fallback; breaks only on paths containing escaped quotes.
  FILE_PATH=$(printf '%s' "$INPUT" | tr -d '\n' | sed -nE 's/.*"(file_path|notebook_path)"[[:space:]]*:[[:space:]]*"([^"]*)".*/\2/p')
fi

# Not a file edit we care about -> allow.
[ -z "$FILE_PATH" ] && exit 0

# Normalize to a path relative to the project root (handles absolute paths,
# relative paths, and symlinked project directories).
case "$FILE_PATH" in
  /*) ABS_PATH="$FILE_PATH" ;;
  *)  ABS_PATH="$PROJECT_DIR/$FILE_PATH" ;;
esac
PARENT=$(dirname "$ABS_PATH")
while [ ! -d "$PARENT" ]; do PARENT=$(dirname "$PARENT"); done
PARENT_REAL=$(cd "$PARENT" && pwd -P)
REST="${ABS_PATH#"$PARENT"}"
ABS_REAL="$PARENT_REAL$REST"

case "$ABS_REAL" in
  "$PROJECT_DIR_REAL"/*) REL_PATH="${ABS_REAL#"$PROJECT_DIR_REAL"/}" ;;
  *) exit 0 ;;  # outside the project -> not our concern
esac

[[ "$REL_PATH" =~ $SOURCE_PATTERN ]] || exit 0

# Allow if any spec has an approval status line, as in the templates:
# "> Status: APPROVED (2026-12-01 / Jane)". Prose that merely mentions the
# phrase, and the untouched template line "Status: DRAFT | ... | APPROVED",
# do not count.
if [ -d specs ] && grep -rlqE '^[[:space:]]*(>[[:space:]]*)?Status:[[:space:]]*APPROVED' specs/ 2>/dev/null; then
  exit 0
fi

echo "Spec gate: no approved spec found in specs/ (need a line starting with 'Status: APPROVED')." >&2
echo "Run /write-spec and get it approved first, or set SKIP_SPEC_GATE=1 for a trivial change." >&2
exit 2
