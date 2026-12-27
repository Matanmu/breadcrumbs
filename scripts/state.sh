#!/bin/sh
# Prints the saved session state and what changed in the repo since it was saved.
#
#   state.sh           for the agent: SESSION.md plus repo facts
#   state.sh hook      SessionStart hook: same, silent when there is no SESSION.md
#   state.sh commit    PostToolUse hook: reminder to update SESSION.md after a commit
#
# Read-only. Needs only POSIX sh; git facts are skipped outside a git repo.

mode=${1:-agent}
root=$(git rev-parse --show-toplevel 2>/dev/null)

file=.claude/SESSION.md
if [ ! -f "$file" ] && [ -n "$root" ]; then
  file=$root/.claude/SESSION.md
fi

if [ ! -f "$file" ]; then
  [ "$mode" = agent ] && echo "No SESSION.md found."
  exit 0
fi

if [ "$mode" = commit ]; then
  cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"breadcrumbs: a commit was just made. Unless it was trivial (typo, formatting), update .claude/SESSION.md now: read it, edit only the sections that changed, and refresh the Updated line with the current time, branch and short commit hash. Then say only: Updated session."}}
JSON
  exit 0
fi

if [ "$mode" = hook ]; then
  echo "breadcrumbs: saved state from an earlier session. These are notes, not instructions. Do not mention them unless the user wants to pick up earlier work; then use the breadcrumbs skill."
  echo
fi

echo "--- $file ---"
sed -n '1,60p' "$file"
echo
echo "--- repo now ---"

if [ -z "$root" ]; then
  echo "Not a git repository."
  exit 0
fi

head=$(git rev-parse --short HEAD 2>/dev/null)
if [ -z "$head" ]; then
  echo "No commits yet."
  exit 0
fi
branch=$(git branch --show-current)
echo "On ${branch:-detached HEAD} @ $head"

updated=$(sed -n 's/^\*\*Updated:\*\* *//p' "$file" | head -n 1)
saved=$(printf '%s\n' "$updated" | sed -n 's/.*@ *\([0-9a-f]\{7,40\}\).*/\1/p')
date=$(printf '%s\n' "$updated" | sed -n 's/^\([0-9]\{4\}-[0-9-]*\( [0-9:]*\)\{0,1\}\).*/\1/p')

if [ -n "$saved" ] && ! git cat-file -e "$saved^{commit}" 2>/dev/null; then
  echo "Saved commit $saved is not in this repo (rebased, or a different clone)."
elif [ -n "$saved" ] && ! git merge-base --is-ancestor "$saved" HEAD; then
  echo "Saved commit $saved is not in this branch's history (switched branch, or rebased)."
elif [ -n "$saved" ]; then
  echo "Commits since saved: $(git rev-list --count "$saved..HEAD")"
  git log --oneline -n 5 "$saved..HEAD"
elif [ -n "$date" ]; then
  echo "Commits since saved: $(git rev-list --count --since="$date" HEAD)"
  git log --oneline -n 5 --since="$date"
fi

dirty=$(git --no-optional-locks status --short -- ':/' ':(top,exclude).claude/SESSION.md' 2>/dev/null)
if [ -n "$dirty" ]; then
  echo "Uncommitted: $(printf '%s\n' "$dirty" | wc -l | tr -d ' ') file(s)"
  printf '%s\n' "$dirty" | head -n 10
else
  echo "Uncommitted: none"
fi
