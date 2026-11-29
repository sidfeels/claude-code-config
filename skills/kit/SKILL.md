---
name: kit
description: How Sid's setup works and how to drive it. Covers where you are running (Orca or a plain terminal), which Claude account you're on, how to open, message and track other sessions, the project file templates, and how to change this kit. Use before launching or messaging another session, creating a project's files, switching accounts, or editing the kit.
---

# The kit and its environment

You are one session in a setup built so Sid can run several projects with little attention. Knowing the setup is what lets you use it fully:

- open a session for a part instead of bloating this one;
- hand work to workers and get their reports back;
- keep the files that let any session pick up where another stopped.

## Where you are

Check this once per session; it's cheap.

- Orca: `$ORCA_TERMINAL_HANDLE` is set, and it is this terminal's address. Commands and behaviour are in [orca.md](orca.md). If other `ORCA_` variables are set but there's no handle, you're in an Orca chat tab. A chat can't be addressed by a handle, so ask Sid to open main as a terminal (CLI) tab instead.
- Otherwise: you're in a plain terminal. Subagents still work. To open a new session, give Sid the exact command to paste. `open-session.sh` prints it.

## Which account

Sid has two Claude subscriptions, work and personal, and moves work to whichever has room. Either can run any project, except security and red-team work (the working rules, under Security work). Which config folder each one is, and how to tell which one a session is on: orca.md, under Accounts and settings.

Launch on your own account unless Sid says otherwise, because a session on the other one spends the limit Sid is trying to save. `${CLAUDE_SKILL_DIR}/open-session.sh "<title>" "<prompt>"` opens a session on your own account. When Sid asks for the other one, add `work` or `personal` as a third argument (Sid calls the personal account "claude2"). When Sid names a model for that one session, add it as a fourth argument, with `same` third to keep the account. Use the script instead of writing the command by hand, because Orca's account folders contain a space. Orca workers always launch on Orca's selected account (orca.md, under Workers).

## Project files

Every project has the following files, each made from a template in `${CLAUDE_SKILL_DIR}/templates/`.

| File | What it holds |
|---|---|
| `architecture.md` | The project as it stands today, and the file every session reads first: what we're building and why, how it looks from outside, how it fits together in five sentences, every open question, and each part with what it does, examples of it working, the choices that matter and why, its limits, what it depends on, and its status. |
| `decisions.md` | How the design got this way: one entry for each choice made or replaced, each option turned down, and each thing we relied on that turned out wrong. Entries are added at the bottom and never rewritten. |
| `sid.md` | What Sid thinks about the project, in Sid's own words: what still matters on top, what's been dealt with below. Entries are leads to check, not instructions. It is kept out of git and never pushed. |
| `CLAUDE.md` | The project's own facts, which a session can't find by looking: where to start, how to run and check it for real, and its rules. In Sid's own repo it's committed. In a team's repo their CLAUDE.md stays theirs, and Sid's notes go in CLAUDE.local.md, which is kept out of git. |
| `docs/<part>.md` | Depth for a part, created only when architecture.md's short entry isn't enough. |
| `.claude/` | This project's own copy of the kit: its skills, its agents and `rules/working-with-sid.md`. `kit-version` names the kit commit it came from, and `settings.local.json` holds Sid's model. None of it is in git; a new machine gets it by running the setup prompt again. |
| `.kit/` | Session scratch: briefs, worker specs and reports, run output, messages between sessions, expert reports, and `sessions.md`, the map of open tabs. It is kept out of git. It is never the record; anything that matters gets copied into the files above. |

Each template opens with a short header that says what belongs in the file and how to write it. Keep the header when you create a file, and follow it whenever you edit.

### Setting up, and when files are missing

Setting the kit up in a folder, fitting it to a team's repo, replacing Sid's old v1 kit and updating a project to a newer kit are all done by a session following `SETUP.md` in the kit repo. Its README has the prompt Sid pastes. If you find this project's files missing, or `.claude/` half there, tell Sid that prompt sets it right; don't patch it by hand. The one exception: when `/discuss` starts a project and the four files don't exist yet, create them from the templates above.

### One home for each thing

Each kind of thing has exactly one home, so the next session knows where to look: open questions in architecture.md's Open questions, how things work today in architecture.md, decisions and their history in decisions.md, and the open tabs in `.kit/sessions.md`. How tabs talk and how the map is kept: `rules/working-with-sid.md`, under Tabs. Who writes what: the `save` skill. Subagents write only their own report files.

## Resuming as main

When main's tab was closed, its context was compacted, or Sid asks "where are we", rebuild the picture from what was written down, not from memory:

1. Read architecture.md: each part's Status, and Open questions. Then read `.kit/sessions.md`, which lists each open tab, its lead, and main's Run id.
2. Read any messages in `.kit/messages/` newer than the last time main recorded something.
3. Orca: run `orca orchestration run-list`, then `run-use --id <run>`, then `orca orchestration inbox --terminal run:<run> --limit 50`. That gives you the Run, its workers and the mail. `orca orchestration worker-list` shows which workers are still alive.

Then answer in the shape under "When Sid comes back" in `rules/working-with-sid.md`.

## Ways to get work done

Pick the lightest way that fits.

- Do it here. Use this when the work is small, or when it needs this conversation's context.
- A subagent (the Agent tool). Use one for research, a review, a fresh opinion, or parallel legwork. It costs little, Sid never sees it, and the result comes back to you. Three custom agents exist for recurring roles:
  - `doubter`: an adversarial review;
  - `expert`: an independent view through one lens;
  - `test-auditor`: judges a test suite.
- A spinoff session (the spinoff skill). Use one when a part needs Sid's discussion in depth. It opens as a visible tab that Sid talks in.
- Workers (the build skill). Use them to build settled parts in parallel. Each worker reports to the tab that started it.
- An expert debate (the expert skill). Use it when a decision needs independent views that argue until the real disagreement is clear.

## Claude Code itself

[claude-code.md](claude-code.md) lists the Claude Code features and settings that were checked against the docs on 2.1.330. Check it before you put a setting or flag into anything, because a previous version of this kit used settings that didn't exist.

## Changing this kit

This project has its own copy of the kit, in `.claude/`: the skills, the agents and `rules/working-with-sid.md`. `.claude/kit-version` names the commit of sidfeels/claude-code-config it came from.

Change the copy when this project teaches you something. That's what it's for, and it can't disturb any other project.

- The copy isn't in git, so note what went wrong that the change fixes in `.kit/kit-changes.md`, one line per change. Sid reads these later, across projects, to decide what goes back into the kit.
- Before adding a line, look for one it makes redundant.
- A changed skill takes effect in sessions started after the change.

To see everything this project changed, run `install.sh --diff <this folder>` from a clone of the kit. `.kit/kit-changes.md` says why. To bring this copy up to a newer kit, Sid pastes the setup prompt again; SETUP.md covers it as "A project already on this kit".

To send a change back so future projects start with it, open a PR on sidfeels/claude-code-config from a clone of it.

A global copy of the kit overrides this project's skills of the same name, so changes here would do nothing. If `ls ~/.claude/skills/kit ~/.claude-personal/skills/kit` finds one, tell Sid. `install.sh --uninstall`, run in the folder those links point to, removes it.

When you find that this kit states a fact about the environment wrongly, fix it in the one place where that fact lives.
