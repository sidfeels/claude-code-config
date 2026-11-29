# Orca: what it does and how to drive it

Sid works mostly in Orca, a desktop app that runs many agent terminals side by side and has an orchestration layer for coordinating them. These facts were checked on Orca 1.4.271. Some were tested live; the rest were read from the source. Where this file and `orca <command> --help` disagree, trust the help, then fix this file.

## Tabs

- Open a terminal tab that runs a command:
  ```
  orca terminal create --title "<name>" --command "<cmd>"
  ```
  The new tab opens without taking focus.
- `orca agent launch --agent claude --surface terminal --prompt "<text>"` is the other way to open an agent tab. It always uses Orca's selected account, so use `terminal create` when the account matters.
- An agent can't choose which pane group a new tab lands in. It lands in the group Sid last clicked, and Sid drags it where they want it. Sid's habit is to keep main on the left with the session in focus beside it, and the other sessions on the right.
- Give every tab a name Sid can scan that says its kind: "Worker: <part>" or "Discuss: <topic>". For a terminal, use `orca terminal rename --terminal <handle> --title "Discuss: evals"`. For a chat, use `orca chat rename --session <id> --name "<text>"`.
- To open a Claude tab on a specific account, use the kit's `open-session.sh`.
- Close a tab with `orca terminal close --terminal <handle> --tab`. Its transcript stays, so `claude --resume` in the folder should bring the conversation back (recalled, not tried on a closed Orca tab).
- `orca terminal list`, `read` and `wait` let you inspect a tab. `orca terminal send` types into one. Don't use `send` to talk to another agent: it can land in the middle of a turn, or on top of Sid's typing. Use messages instead.

## Messages between sessions

- Send a message with:
  ```
  orca orchestration send --to <handle> --subject "<short>" --body-file <file>
  ```
  The handle is the recipient's `$ORCA_TERMINAL_HANDLE`.
- Always send the message from a file with `--body-file <file>`. Inside `--body "..."`, the shell expands backticks and `$`, which mangles the text, and a backticked command would actually run.
- Orca wakes the recipient by typing "You have N orchestration messages. Run `orca orchestration check …`" into its terminal. The recipient runs that command to read the message. To read one message whole, use `orca orchestration inbox --terminal <handle> --limit 1 --full`. Without `--full`, `inbox` previews each body in 200 characters.
- To wait inside one turn, use `orca orchestration check --wait --timeout-ms <ms>`.
- To answer a question, use `orca orchestration reply --id <message id> --body-file <file>`; without a reply the question stays pending.
- To message a worker, use `send --to dispatch:<id> --subject "<topic>" --body-file <file>`. The subject is required.
- To recover mail after losing context, use `orca orchestration inbox --terminal run:<run> --limit 50 --full`.
- Delivery from a worker to its coordinator was verified live. The CLI help calls a terminal handle a "legacy handle" and lists `run:<id>` and `dispatch:<id>` as the other addresses. Either way, the file in `.kit/messages/` is the record, and the message body points to it.
- Name each message file `<date>-<from>-to-<to>-<n>.md`, so "messages since Sid was last here" is a plain listing.
- Orca protects an unsent draft in the recipient's input box for only 10 minutes after the last keystroke. A half-typed message older than that can get mixed into the wake-up text.

## Workers (supervised, report back)

- Start a worker:
  ```
  orca orchestration worker-start --environment local --spec-file <file> --task-title "Worker: <part>" --worktree current --agent claude --model <id>
  ```
  `--task-title` names the worker's tab. The spec is the worker's whole brief. Orca puts a preamble in front of it that tells the worker how to ask and how to report. `--environment local` keeps the worker on this machine even when a paired server is selected.
- Orca's guide says to start at most about four workers at once and the rest as those report. If `worker-start` fails, don't run it again; do only what the CLI prints.
- A finished worker sends `worker_done` with a short report (it can name a report file with `--report-path`), and Orca wakes the coordinator, which is the session that started the worker. `orca orchestration worker-read` shows a worker's output.
- A worker can ask the coordinator a question with `orca orchestration ask`, and Orca wakes the worker with the answer.
- Finished workers close by themselves, a worker in `current` about 2 minutes after it reports. `orca orchestration send --to dispatch:<id>` reopens one as a follow-up task, which reports with `worker_done` again. `orca orchestration worker-list` lists the Run's workers, released ones included, with their dispatch ids. `--keep-open` is only for a worker whose chat Sid will keep using; release one with `orca orchestration worker-release --dispatch <id>` when no one needs it.
- When Sid types into a busy worker, the message is queued until the worker's whole turn ends. That can be after the worker has already reported. To steer a worker right away, Sid presses Stop (Esc) in its tab and then types.
- A worker runs on the model `--model` names, and without the flag on a model Orca picks. Whether it would follow the project's settings.json `model` instead is untested, so pass the flag.
- The coordinator gets a "stopped without reporting" alert whenever a worker ends its turn without reporting: when Sid starts chatting with it mid-task (one alert, then silence), and when it ends its turn to wait on its own background run.
- After a worker reports, anything Sid types in its tab is untracked new work, and main isn't told. That's why a change after a report goes through main, as a follow-up with `send --to dispatch:<id>`, which Orca tracks.
- Workers launch on Orca's selected account; there's no flag to choose one. To check whether it's this session's:
  1. Run `orca account list`.
  2. Find this session's account. If this session runs on an Orca-managed account, its `$CLAUDE_CONFIG_DIR` contains the account id. Otherwise compare emails: `$CLAUDE_CONFIG_DIR/.claude.json`, or `~/.claude.json` when the variable is unset.

  If it isn't, tell Sid before launching. The only way to put workers on the other account is to change Orca's selected account, which changes it for every new launch. With the "Never restart" setting, running sessions keep their account.
- A Run (Orca's record of a coordinator and its workers) is tied to the main tab and deleted about a day after it settles. A new main in another tab picks up an existing Run with `orca orchestration run-list`, then `run-use --id <run>`. The Run doesn't last, so record the Run id on main's line in `.kit/sessions.md`.
- `orca skills get orchestration` prints Orca's own full guide.

## Worktrees

- `--worktree current` runs the worker in this same folder. This is the default for building: every part sees the others' code, the docs stay single, and there is nothing to merge. The cost is that nothing stops two workers from editing the same file, so give each part folders it owns and keep shared files with main. The git index is shared too, so workers don't commit; main commits checkpoints.
- `new-child` and `new-top-level` create a separate checkout under `~/orca/workspaces/<repo>/<name>`, on its own branch, started from the last commit. That means none of the uncommitted work. Files kept out of git are missing unless the repo lists them in `.worktreeinclude`: `.env`, data folders, and the kit's own copy in `.claude/`. Sid's model still applies, because Claude Code reads `settings.local.json` from the main checkout. Orca never merges a worktree back. Use one only for a throwaway experiment.

## Accounts and settings

- A session's account is its config folder, `$CLAUDE_CONFIG_DIR` (`~/.claude` when unset). `claude` in a plain terminal is the work account, in `~/.claude`. `claude2` is a shell alias for the personal account, in `~/.claude-personal`, and `claude-personal` is the same alias under its older name. Inside Orca, `claude` and every tab Orca opens use Orca's selected account, kept in `~/Library/Application Support/orca/claude-profiles/<id>/home`.
- To see which account a session is on, type `/status` in it, or read `oauthAccount` in `$CLAUDE_CONFIG_DIR/.claude.json` (`~/.claude.json` when the variable is unset).
- Each account keeps its own settings.json: the permission mode, user-level hooks and sandbox settings. `~/.claude-personal` has almost none, so a session there asks before most actions unless Sid copies the settings over.
- Orca keeps one selected account for new launches: `orca account list` shows it, and `orca account select --agent claude --account <id or email>` changes it. That setting is global. Switching it from the CLI or a phone can restart running sessions on the old account and break workers. The fix is the setting "When you switch accounts while Claude is running: Never restart".
- Orca gives each managed account its own folder and fills it from `~/.claude` when it sets the account up: folders are linked, settings are copied, and CLAUDE.md is written as an import. The kit doesn't depend on this, because it lives in each project's `.claude/` folder, which Claude Code reads on any account. It matters only for Sid's own user-level skills and settings. This was read from the 1.4.271 setup code.
- In an Orca terminal, `claude` is a shell function that starts Claude on the selected account. It steps aside when `CLAUDE_CONFIG_DIR` was set by hand to another folder, so `claude-personal` still gives the personal account there. This was read from the 1.4.271 code, not run in a tab; `/status` in the session shows the account.
- Agents that Orca itself launches (`agent launch`, and workers) run with permission prompts skipped (full access) by default. A `claude` started by a command in a terminal tab, as `open-session.sh` does, uses that account's own permission mode. On the work account that mode is `auto`.
- Orca calls need the sandbox off unless the user's settings exclude them. Inside Claude's sandbox, calls that reach the running app fail with `runtime_access_denied`; `--help` works. `sandbox.excludedCommands` in the account's `~/.claude/settings.json` can list `orca orchestration *` and `orca terminal *`, plus an entry matching the open-session.sh call, because a script that calls orca doesn't match `orca *`. An excluded command still goes through the permission mode (read in the docs, not tried). Sessions can't write user settings, so that change is Sid's.
- Keep hibernation off. A sleeping main misses reports.

## Avoid

- Claude Agent Teams. Orca shows them as split panes, but a team dies with its lead session and isn't connected to orchestration.
- Orca artifacts. They upload to share.onorca.dev. Never put safety or security material there.
