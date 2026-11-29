---
name: save
description: Put everything worth keeping from this session into the project files, tell its lead what it must do, and leave the tab for its lead to close. Use for /save, "save", "wrap up", or before closing or clearing a session.
---

# Save

Sid keeps sessions open for fear of losing what's in them, and the tabs pile up. Saving removes that fear. Once it's done, everything a later session needs is in the files, and the tab's lead closes it.

## Who writes what

What a session writes down is what later sessions build on, so the writer must have seen what it records.

- A tab writes the project files for its own job directly: its part's lines in architecture.md, the decisions it made or heard, its results. Only parallel workers sharing one folder don't. They put everything in their report, and the tab that started them records it.
- Only a session that heard Sid directly writes to sid.md, or records "Sid" as the one who decided something.

## What to keep

Go through the whole session, not just its end. Send each thing to its one home:

- Decisions go in decisions.md, one entry each, with the real reason and who decided (see its header). That covers choices made or replaced, options turned down, and things we relied on that turned out wrong.
- How things work now goes in the part's entry in architecture.md. Depth goes in docs/<part>.md.
- Sid's thoughts, worries, hunches and taste go in sid.md, in Sid's own words (see its header), including the ones that went nowhere. Each should be there already, so check Sid's messages since the last save against sid.md, then add what's missing and name it in your reply. Only Sid moves one to "Dealt with"; when you think one is answered, ask in your reply.
- A rule Sid set for this project goes in CLAUDE.md, under "Rules for this project", with its reason. In a team's repo it goes in CLAUDE.local.md instead, because their CLAUDE.md is theirs.
- Anything unresolved goes in architecture.md, under Open questions, tagged with the part and with who must answer.
- Measured results go in docs/<part>.md, under Results, with how to reproduce them.
- How far a part has got goes on its Status line in architecture.md.

Leave out anything the files or git already hold. Leave out the back-and-forth that led to a decision, too: the decision's "why" carries what matters.

## Check architecture.md and decisions.md

architecture.md describes the system as it is today. If you changed it, search it for words that mean history leaked in:

```
grep -inwE 'now|previously|formerly|updated|no longer|used to|anymore' architecture.md
```

The header's own rule matches; skip it. Rewrite every other hit as a plain statement of how the system works. The story of the change goes in decisions.md.

Then check the two files against each other:

- If architecture.md changed and decisions.md didn't, find the entry you owe. A change of wording alone owes none.
- Old entries in decisions.md are never rewritten. `git diff HEAD -- decisions.md | grep '^-' | grep -v '^--- a/'` should print nothing. If it prints a line, put the old entry back and add a new one instead.

## Check sid.md stays private

sid.md holds what Sid wouldn't say in public. Before anything is committed:

```
git check-ignore -q sid.md || echo "sid.md is NOT ignored"
```

If that prints, stop and add `/sid.md` to `.git/info/exclude` before doing anything else.

## Tell your lead

Skip this if Sid is your lead. Your lead is on your line in `.kit/sessions.md`.

Write `.kit/messages/<date>-<tab>-to-<lead>-<n>.md`. Say what your lead must do (commit these files, change a part it owns), which files you changed, and what's still open and who must answer it. Everything else is already in the files. Send it with `orca orchestration send --to <lead's handle> --subject "saved: <tab>" --body-file <that file>`. In a plain terminal, tell Sid to point the lead at the file.

## Reply

Use the shape under "When Sid comes back" in `rules/working-with-sid.md`, ending with "Saved. <lead> closes this tab." If Sid is your lead, end with "Saved. Close this tab when you like."
