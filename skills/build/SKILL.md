---
name: build
description: Build settled parts in parallel with workers that report to this main session, then integrate, prove the whole thing end to end, and commit a checkpoint. Use for /build, "start building", or a build wave once parts in architecture.md are settled.
argument-hint: "[parts]"
---

# Build

Parallel building is fast, and it goes wrong in four ways:

- Workers build on assumptions that were never settled.
- Their work drifts apart, or collides in the folder they share.
- Sid's attention gets spread across many tabs.
- The wrong thing gets built well, and nobody notices until it's finished.

The answers are to build only what's settled, to give every worker a contract and folders it owns, to keep main as the one place that integrates, records and reports, and to show Sid real output early and after every wave.

## Before the first wave

Build only parts whose Status in architecture.md says settled and that have their "Works when" examples. A part that is still being discussed will be rebuilt. A part with no examples has no agreed meaning of "done", so get them from Sid first (the discuss skill).

Check that the reviewers exist: `ls .claude/agents` should list `doubter.md` and `test-auditor.md`. If it doesn't, the kit isn't fully installed in this project. Tell Sid to paste the setup prompt from the README of sidfeels/claude-code-config, which fixes it.

Make the first wave a skeleton: the thinnest version of the whole path that runs for real, with each part a stub that keeps its promises. Then parts fill in something that already runs, and integration problems show up on the first day instead of the last.

The skeleton needs every part's contract settled, not its internals. One worker, or main itself, builds it and owns everything: every folder, the dependencies, the config, and the keys every part will need. That's why later waves rarely need to touch shared files. Skip the skeleton only when the project has a single part.

When the skeleton runs, show Sid what came out of it before any part is filled in: the real output, not a description of it. Ask whether this is the thing Sid meant. A wrong picture caught here costs one thin skeleton. Caught after a wave, it costs the wave.

If the folder isn't a git repository yet, run `git init`, then `install.sh --project` again from a kit clone, so the kit's files are listed in `.git/info/exclude` before the first commit.

## Planning a wave

For each part in the wave, write `.kit/specs/<part>.md`. The worker starts with no memory of this conversation. It has the spec, the project files, and the preamble Orca adds, which tells it how to ask and how to report. Most of what goes wrong in a wave was decided by what the spec said or left out, so write it like a handoff to a capable colleague who missed every meeting.

Three rules for the whole spec:

- Point to the files for anything they hold. Where you include text, copy it word for word, because a reworded contract is a different contract.
- Mark anything that is your guess as a guess. A worker can't tell your assumption from a decision.
- Keep it to about a page. A worker skims a long spec the way Sid skims a long reply.

The spec covers:

- **Goal:** what the part is for, and why it matters to the whole.
- **Builds:** the decisions.md entry or architecture.md line this part carries out, and who decided it. If it says "agent" and the change is one Sid would want to see first (a contract, a rule users will see, money), ask Sid before you start the worker.
- **Read first:** architecture.md whole, then this part's entry and the entries of the parts it depends on; the entries in decisions.md that name this part; docs/<part>.md if it exists.
- **Done when:** the part's "Works when" examples, copied word for word. Each one has to run for real, with its command and output saved. Add any other proof the part needs: a real run where it touches real systems, tests where it's pure logic. Say whether a failing command means the work failed or is the thing to capture.
- **Not in scope:** what to leave alone even if it looks useful: other parts, extra options, tidying code the worker doesn't own. Whatever a worker adds that nobody asked for is debt.
- **Concerns:** Sid's worries and hunches about this part (sid.md, under "Still matters"), and what the people it's for care about (architecture.md, "From the outside"). Ask the worker to say in its report how it handled each one.
- **Owned folders.** Shared files belong to main: architecture.md, decisions.md, sid.md, dependency files, config, and anything two parts touch.
- **Rules,** each with its reason:
  - Load the `tests` skill before writing or changing any test, because "it's a small change" is the usual reason a test can't fail.
  - Don't commit, and don't run git commands that change the working tree or index (stash, checkout, reset, restore, clean, add). Other workers' uncommitted work lives in the same folder, and those commands can erase it.
  - Don't install, remove or upgrade packages; ask main. Lockfiles are shared, and one worker's install can undo another's.
  - Write real-run output under `.kit/runs/<part>/`, so two workers' runs never mix.
  - Don't edit files you don't own. If you need a change in one, ask main.
  - Ask main when the spec and the files don't answer something and a wrong guess would change the contract, a "Works when" example or another part, or would spend money or quota. Use `orca orchestration ask --question "<plain words>"`, carry on with work that doesn't depend on the answer, then end your turn; Orca wakes you with it. Decide anything smaller yourself and list it in your report. Never wait on Sid directly.
  - Before you end your turn to wait on your own background run, send main one line: "waiting on <run>, about N min" (`orca orchestration send --subject "waiting: <part>" --body-file <file>`; with no `--to`, a worker's mail goes to the tab that started it). Orca tells main that a worker which ends its turn has stopped without reporting, and the line tells main to expect it.
- **Report:** write the full report to `.kit/reports/<part>.md`, and give that path in your short message to main (`worker_done` takes `--report-path`), so the detail survives the handoff. The report says:
  - what was built;
  - for each "Works when" example, the command you ran and where its output is;
  - everything faked, stubbed, skipped or hard-coded, however small. This is where debt hides, and main can only record what it's told;
  - every decision you made alone, with why;
  - how you handled each concern;
  - anything that changes the contract or touches another part;
  - what you're unsure of, and how far you checked each claim.

Parts that would edit the same files either go in different waves or become one part.

## Launching

**Orca.** Start one supervised worker per part, all in this folder:

```
orca orchestration worker-start --environment local --spec-file .kit/specs/<part>.md --task-title "Worker: <part>" --worktree current --agent claude --model <model>
```

`<model>` is Sid's model for this project: `model` in `.claude/settings.local.json`, else in `.claude/settings.json`. If neither sets one, ask Sid once. A model Sid names for one worker goes on that start only. orca.md, under Workers, has why each flag is there, the limit of about four at once, what to do when a start fails, and the account check to do before launching. Record only the Run id, on your own line in `.kit/sessions.md`, because Orca lists the workers.

**Elsewhere.** Use background subagents, one per part, each with the spec as its prompt. A separate worktree is only for a throwaway experiment (orca.md, under Worktrees).

## While it runs

- **Wait for messages without polling.** In Orca, end your turn, and the next message wakes you.
- **Answer questions with `orca orchestration reply --id <message id> --body-file <file>`.** Answer from the files and this conversation. When the question is Sid's call, put it to Sid the way `rules/working-with-sid.md` says: every option with what it leads to and costs, and no lean.
- **Pass a note to a worker with `orca orchestration send --to dispatch:<id> --subject "<topic>" --body-file <file>`.** The subject is required.
- **Don't edit folders a worker owns.**
- **A "stopped without reporting" alert** is expected after the worker's "waiting on" line, or when Sid is chatting with it. Otherwise the worker is stuck: read it with `orca orchestration worker-read --dispatch <id>` and help it.

`orca skills get orchestration` prints Orca's full guide for anything not covered here.

## When a worker reports

1. Read the full report file, not just the message, and check how far each claim was proven. A claim with no evidence is unchecked.
2. Record it for the worker. Update the part's architecture.md entry: what changed, and its Status line. Write "ran for real" only if the report shows the command and its output, or you reran it.
3. Write everything the report lists as faked, skipped or hard-coded on the part's Limits line, so nobody later mistakes a stand-in for the real thing.
4. Log each decision the worker made alone in decisions.md, as "Decided by: agent".
5. Note anything that affects other parts.

## End of a wave

1. Run the whole thing end to end, for real.
2. Commit a checkpoint, "wave N: <parts>". Any part can then be compared against it, or rolled back on its own, later.
3. Review the wave with fresh eyes:
   - Give the `doubter` agent the riskiest part's code and contract, not your opinion.
   - Run the `test-auditor` agent on this wave's tests.

   Both work on the committed checkpoint. Fix what holds up, and commit again.

Then show Sid what the wave produced: each part's "Works when" examples as they ran, with their output. Sid can judge output, and shouldn't have to judge code. Ask whether it's what Sid meant.

Then tell Sid where things stand, in the shape under "When Sid comes back" in `rules/working-with-sid.md`, and name what's still a stand-in.

## Review

Sid reviews output here, not in workers' tabs. A change after a report goes to its worker as a follow-up (`orca orchestration send --to dispatch:<id>`), or to a new worker of one. Then update the files. If the contract changed, tell any worker still running on a part that uses it, and rerun the proofs of every part whose "Depends on" names it. Commit "review: <part>: <change>", so each accepted change stays separable.

Fixing an old part works the same way. First reproduce the failure for real. If the design was wrong, the part goes back to discussion. If the build was wrong, the fix is a new wave of one.
