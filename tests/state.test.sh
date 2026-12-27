#!/bin/sh
# Run: sh tests/state.test.sh
script=$(cd "$(dirname "$0")/.." && pwd)/scripts/state.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
failed=0

has() { # name, output, expected substring
  case $2 in
    *"$3"*) echo "ok   $1" ;;
    *) echo "FAIL $1: expected '$3' in:"; echo "$2"; failed=1 ;;
  esac
}
is() { # name, output, expected
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2'"; failed=1; fi
}
save() { mkdir -p .claude; printf '# Session\n\n**Updated:** %s\n\n## Focus\nתשלומים\n' "$1" > .claude/SESSION.md; }
commit() { echo "$1" >> file; git add file; git commit -qm "$1"; }

mkdir "$tmp/plain dir"; cd "$tmp/plain dir" || exit 1
is  "no file, hook is silent" "$(sh "$script" hook)" ""
is  "no file, commit is silent" "$(sh "$script" commit)" ""
has "no file, agent is told" "$(sh "$script")" "No SESSION.md found."
save "2026-01-01 10:00"
has "outside git" "$(sh "$script")" "Not a git repository."

git init -q -b main "$tmp/repo"; cd "$tmp/repo" || exit 1
save "2026-01-01 10:00"
has "no commits" "$(sh "$script")" "No commits yet."
commit one
save "2026-01-01 10:00 · main @ $(git rev-parse --short HEAD)"
out=$(sh "$script" hook)
has "keeps non-ASCII content" "$out" "תשלומים"
has "nothing new" "$out" "Commits since saved: 0"
has "SESSION.md itself is not dirty" "$out" "Uncommitted: none"
commit two
echo x > new
out=$(sh "$script")
has "counts new commits" "$out" "Commits since saved: 1"
has "lists new commits" "$out" "two"
has "lists dirty files" "$out" "?? new"
mkdir -p sub; has "works from a subdirectory" "$(cd sub && sh "$script")" "Commits since saved: 1"
has "commit reminder is JSON" "$(sh "$script" commit)" '{"hookSpecificOutput"'

saved=$(git rev-parse --short HEAD)
save "2026-01-01 10:00 · main @ $saved"
git checkout -q -b other HEAD~1
has "switched branch" "$(sh "$script")" "not in this branch's history"
save "2026-01-01 10:00 · main @ deadbeef"
has "unknown commit" "$(sh "$script")" "not in this repo"
save "2020-01-01 10:00"
has "old format falls back to date" "$(sh "$script")" "Commits since saved: 1"

exit $failed
