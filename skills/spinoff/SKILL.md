---
name: spinoff
description: Open a separate Orca tab for one part (or two or three closely related parts) that needs deep discussion. A brief gives it the context to start. Use for /spinoff, or when a part needs more depth than the main session should hold.
argument-hint: "<part or parts>"
---

# Spinoff

The main session holds the whole project, and going deep on one part would crowd that out and rot main's context. A spinoff gives the part its own session. It starts from a brief instead of from zero, and it ends with `save`, which writes everything back into the project files and tells its lead. Nothing should live only in a spinoff's conversation.

Put two or three parts in one spinoff when they share most of their decisions. Give a part its own spinoff when it would fill most of a session by itself.

## 1. Write the brief

Write `.kit/briefs/<part>.md`. Apart from the project files, it's the only context the new session has. Write it like a handoff to a capable colleague who missed the meeting. Include:

- What this part is, and why it matters to the whole.
- What to read first: architecture.md whole, the entries in decisions.md that name this part, and sid.md under "Still matters".
- What's already decided that constrains it. Point to the lines in architecture.md and decisions.md rather than restating them. Where you do include text, copy it word for word.
- The concerns that touch this part: Sid's (from sid.md and this conversation, in Sid's words), and those of the people it's for (architecture.md, "From the outside").
- The open questions for this part, from architecture.md's Open questions, plus anything you suspect nobody has raised yet.
- What done looks like:
  - the part is settled, and has its "Works when" examples in Sid's words;
  - it is written into architecture.md, and into docs/<part>.md if it needs depth;
  - Sid has confirmed it in five sentences.
- What isn't this session's to change: the other parts. If the discussion changes one, it tells its lead.
- Its kind: discuss (settles a part with Sid, and never changes code) or run (carries out a settled plan, like a rehearsal).
- These instructions: "Your lead is on your line in `.kit/sessions.md`, and the Tabs rules in `rules/working-with-sid.md` apply. Start with the discuss skill and finish with the save skill. Open by telling Sid in a few lines what you take this part to be and what's still open."

Keep your own opinion on contested choices out of the brief, or mark it as one view among several, so the spinoff thinks fresh. Mark anything that is your guess as a guess, because the spinoff can't tell your assumption from a decision.

## 2. Open the session

Run the kit's script:

```
"${CLAUDE_SKILL_DIR}/../kit/open-session.sh" "Discuss: <part>" "Read .kit/briefs/<part>.md and follow it."
```

The script opens a tab on this session's account, with the project's model. Outside Orca it prints the command for Sid to paste instead. Don't build the command by hand. When Sid names the other account or a model for this spinoff, pass them as the third and fourth arguments; the `kit` skill, under Which account, says how.

## 3. Hand over

In Orca, `open-session.sh` adds the tab's line to `.kit/sessions.md`, with you as its lead. Tell Sid in one line the tab's name, and to say "save" there when the part feels settled.

When its save arrives, read the changed files, not just the message. Check its decisions against the rest of the design, tell Sid in one line if another part is affected, then close the tab (Tabs, Closing).
