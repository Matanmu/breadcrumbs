---
name: breadcrumbs
description: >-
  Saves and restores where work stopped, in a small .claude/SESSION.md that is
  checked against git. Use when the user wants to pick up earlier work
  ("where were we", "let's continue", "catch me up"), save state
  ("checkpoint", "save state", "update session", "before clear"), or stop for
  the day ("done for today", "wrapping up", "continue tomorrow"), in any
  language (e.g. Hebrew "איפה היינו", "המשך", "שמור מצב", "סיימנו להיום").
  Also use after a meaningful commit in a project that has .claude/SESSION.md.
license: MIT
---

# Breadcrumbs

Session continuity in one file. Reading it back takes three lines.

`.claude/SESSION.md` lives at the repository root (or in the current directory
outside git). Use that path in every agent, so a session started in one can be
continued in another.

---

## Resuming

1. Get the state. If a `breadcrumbs:` block with SESSION.md and `repo now` is
   already in your context from the start of this session, use it. Otherwise
   run `scripts/state.sh` from this skill's directory, with the project as the
   working directory. If you can't run it, read `.claude/SESSION.md`, then
   check `git status --short` and the recent `git log` yourself.
2. **Trust the repo over the file.** If a commit since the save already did
   what `Next` says, or the work moved to another branch, don't repeat the old
   plan as if it were current.
3. Reply in exactly this format, in the user's language, with nothing before
   or after it:

```
📍 Last: <Focus, one line>
⏸️  Stopped at: <one line>
➡️  Next: <first item still to do, one line>
```

Add one fourth line only when the file and the repo disagree, or the file is
more than 30 days old:

```
⚠️  <what changed since, e.g. "3 commits since this was saved, webhook tests are already in">
```

If there is no SESSION.md:

- The project already has `CLAUDE.md` or `AGENTS.md`: offer in one line to
  create SESSION.md. On yes, ask what the current focus is and write it from
  `references/session-template.md`.
- It has neither, but looks like a real project (`.git`, `package.json`,
  `pyproject.toml` or similar): offer in one line to scan it and draft both
  files. On yes, follow `references/bootstrap.md`.
- On no: carry on without creating anything.

---

## Saving

Save without asking, and say only "Updated session.":

- after a commit that isn't trivial (typo, formatting)
- when a feature, a significant fix or an architectural decision is done
- when the user asks to save, is about to clear, or is stopping for the day

Don't save after ordinary edits or questions, and don't create SESSION.md in a
project that has none unless the user asked to save or agreed to it.

How to save:

1. Read the current file first. The user or another session may have changed
   it. Edit only the sections that changed and keep manual additions.
2. Set the first line to the current time, branch and short commit hash:
   `**Updated:** YYYY-MM-DD HH:MM · <branch> @ <hash>`. The hash is how the
   next session knows what happened since. Outside git, write only the time.
3. Keep the sections and limits in `references/session-template.md`. `Recent
   context` holds at most 3 one-line bullets: drop the oldest to add one.
4. If `Focus` describes different unfinished work, keep that as one bullet
   under `Open` instead of losing it.
5. Point to plans, issues and PRs by path or URL. Don't copy them in.
6. Never write secrets, tokens or personal data.

Older files have no branch or hash on the `Updated` line, and may be
malformed. Read what you can and fix the format on the next save. Never delete
the user's content without asking.

---

## What goes where

| | Holds | Example |
| - | - | - |
| `.claude/SESSION.md` | Work in progress | "Stopped at the refund handler" |
| `AGENTS.md` / `CLAUDE.md` | How the project is now | "Migrations run on deploy" |
| The agent's own memory | Lessons and user preferences | "Prefers small PRs" |

Don't write the same fact in two of them. When an architectural decision, a
stack change or a new convention is final, record it in the project's
instructions file and remove it from SESSION.md.

Use the instructions file the project already has. If `CLAUDE.md` only imports
`AGENTS.md`, edit `AGENTS.md`. Keep its structure.

---

## Limits

- The summary is three lines, or four with the warning. No intro, no closing
  offer.
- SESSION.md stays under about 400 tokens.
- `examples/` is documentation for people. Don't read it.
