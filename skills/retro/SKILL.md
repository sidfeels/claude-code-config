---
name: retro
description: Explain what happened over recent sessions, what it cost Sid, and the few changes that would stop it happening again. Started only by Sid with /retro.
argument-hint: "[project, sessions or date range]"
disable-model-invocation: true
---

# Retro

A retro answers two questions for Sid: what happened, and what should change so it doesn't happen again. A good change deletes or sharpens a line more often than it adds one.

## 1. Find the moments

Transcripts are the `*.jsonl` files under `~/.claude/projects/` and `~/.claude-personal/projects/`, in the folder whose name matches the project's. Sid's messages are `"type":"user"` entries with text Sid typed. Leave out tool results, skill bodies, Orca wake-ups, and a first prompt that is a brief. Never read transcripts in this session. Give them to subagents, a few sessions each, and have each one write its moments, with Sid's exact words, to `.kit/retro/<date>/<batch>.md`. If a safety filter stops one, note it and move on.

Look for three things:
- Sid corrected or re-explained something.
- Sid asked for something shorter or simpler, or asked again.
- Something called done turned out not to be.

Also read decisions.md's "found wrong" entries since the last retro. Note one thing that went well, so it gets kept.

## 2. Tell Sid what happened

Use under ten lines: what Sid was trying to get done, the three to five moments that cost the most (each in Sid's words), and the causes they share.

## 3. Propose

Take the top three causes. For each, give the change, where it lives ("Fix the cause where it lives" in `rules/working-with-sid.md` gives the order), and the line it deletes. Change nothing until Sid picks. The rest goes in the retro file.

## 4. Apply

Project changes go in the project. Kit changes go in this project's `.claude/`, each with its moment quoted in `.kit/kit-changes.md`. Tell Sid which of them would help every project.
