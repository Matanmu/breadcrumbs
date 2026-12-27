# breadcrumbs

A skill that lets your coding agent pick up where you left off.

One small file, `.claude/SESSION.md`, checked against git every time it's read.
Works in Claude Code, Codex, Cursor and other agents that support
[Agent Skills](https://agentskills.io).

---

## The problem

Agents remember more than they used to. Claude Code has auto memory and
`--continue`, and most agents load `AGENTS.md` or `CLAUDE.md`. But after
`/clear`, on a new day, or when you switch from one agent to another, there is
still no short answer to "what was I in the middle of?". And saved notes go
stale: you commit, switch branches, and the note still describes yesterday.

## The fix

- **`.claude/SESSION.md`**: work in progress. Current focus, where you
  stopped, next step, and the commit it was saved at.
- **`AGENTS.md`** or **`CLAUDE.md`**: how the project is now. Breadcrumbs uses
  the one you have.

Say "where were we" and you get:

```
📍 Last: Adding Stripe webhook handling for subscription lifecycle events
⏸️  Stopped at: src/webhooks/stripe.ts:84 — handleSubscriptionCanceled, proration decision pending
➡️  Next: Check Stripe docs on proration, then finish the handler
⚠️  2 commits since this was saved, webhook tests are already in
```

The last line appears only when the repo has moved on since the save, or the
file is over 30 days old.

---

## Install

Pick one way. Installing it twice loads it twice.

### Claude Code

```
/plugin install breadcrumbs --marketplace matanmu/breadcrumbs
```

This needs Claude Code 2.1.275 or later. It includes two small hooks, which run
[`scripts/state.sh`](scripts/state.sh), a read-only shell script with no
network access:

- **Session start, `/clear` and compaction**: loads SESSION.md and what
  changed in git since. Prints nothing in projects without a SESSION.md.
- **After `git commit`**: reminds the agent to update SESSION.md.

### Codex, Cursor and other agents

```bash
npx skills add matanmu/breadcrumbs
```

The hooks run only in Claude Code. Elsewhere you get the skill alone, so say "where were we" to load the state.
In Codex you can also call it by name with `$breadcrumbs`.

### With git

```bash
git clone https://github.com/matanmu/breadcrumbs.git ~/.claude/skills/breadcrumbs
```

Claude Code loads the hooks from here too. Start a new session after
installing.

### Upgrading from v0.1

`git pull` in `~/.claude/skills/breadcrumbs`. This adds the two hooks above,
which v0.1 didn't have. To keep only the skill, run
`claude plugin disable breadcrumbs@skills-dir`. Your existing SESSION.md files
work as they are and get the new `Updated` line on the next save.

---

## Use

### First time on a project

Just say "let's continue" or "where were we" in any session.

If the project doesn't have breadcrumbs set up yet, the skill will offer to
scan and draft the files for you:

> "This project doesn't have breadcrumbs set up. Want me to scan it and draft
> AGENTS.md + SESSION.md? (yes/no)"

Say yes, answer 1-2 questions, approve the draft. Done.

### Ongoing usage

Breadcrumbs updates SESSION.md automatically at natural breakpoints:
meaningful commits, completed features, architectural decisions, winding-down
signals ("I'm out", "done for today").

You can also trigger it explicitly:
- "checkpoint" / "save state" / "update session"
- "before clear"
- "done for today" / "wrapping up"

When returning to a project:
- "where were we" / "let's continue" / "catch me up" / "resume"
- Or just start your first message — if it implies picking up prior work,
  breadcrumbs activates.

Works in any language. Say "המשך" or "איפה היינו" — it understands.

---

## .gitignore recommendation

`SESSION.md` is per-developer state, not team-shared. Add it to `.gitignore`:

```
.claude/SESSION.md
```

`AGENTS.md` / `CLAUDE.md` **should** be committed: it's shared project knowledge.

---

## Example lifecycle

**Day 1, morning** — new project, first session:
- Say "let's continue"
- Skill offers bootstrap, you approve
- `AGENTS.md` and `.claude/SESSION.md` created

**Day 1, evening** — wrapping up:
- Say "done for today"
- Skill updates SESSION.md with current focus, stopped position, next steps
- "Updated session."

**Day 2, morning** — new session:
- Say "where were we"
- Skill reads SESSION.md:
  ```
  📍 Last: ...
  ⏸️  Stopped at: ...
  ➡️  Next: ...
  ```
- You're in context. Start working.

---

## Philosophy

**Minimal.** Two files, roughly 1,000 tokens per session including the skill's
description and the git check. If something
is obvious from `package.json` or the file tree, it doesn't go in AGENTS.md.

**Opinionated.** No configuration. The format is fixed. The token budget is
fixed. Users who want something different — fork it.

**Cheap.** The whole point is to cost less than re-explaining context. If the
files get bloated, they defeat themselves. Aggressive minimalism is a hard
constraint, not a preference.

---

## Contributing

Run `sh tests/state.test.sh` after changing the script.

Bug reports and install issues: open an issue.

Feature requests: read the philosophy section first. If your feature adds
configuration, a new file type, or grows the token budget — it won't be merged.
Breadcrumbs is intentionally small. Fork if you need more.

---

## License

MIT — see [LICENSE](LICENSE).
