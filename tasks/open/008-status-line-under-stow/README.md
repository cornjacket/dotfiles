# 008 — Status-line script under Stow

## Context

Claude Code draws its status line with `~/.claude/statusline-command.sh`.
The file is not in this repo, so a new machine does not get it.
The owner rewrote the script on 2026-08-20.
It now prints `<workspace>/<repo> ⎇ branch[*]` instead of the folder's basename.
A bare basename is ambiguous in this layout: repos sit inside workspace folders, and worktrees sit at `<repo>/<branch>`.
`~/.claude/settings.json` runs the script as `bash ~/.claude/statusline-command.sh`. That path must keep working.
The old version is at `~/.claude/statusline-command.sh.bak`.

## Steps

1. Move the real file to `claude/.claude/statusline-command.sh` in this repo. Keep its mode.
2. Run `stow -t ~ claude`. Stow must link only the file.
   If Stow reports a conflict or folds a directory, stop and report. Do not force it.
3. README.md: add a "What's here" row for the file. Add its path to both `test -e` check loops.
4. Commit with the repo's commit schema. Do not push.

Out of scope: `~/.claude/settings.json`, and the `.bak` file. The owner deletes the `.bak` file.

## Verification

- `readlink ~/.claude/statusline-command.sh` points into this repo.
- `test -e ~/.claude/statusline-command.sh` passes.
- The script, run once with a sample JSON on stdin, prints a status line.

## Known limits

- The status line shows the session root. It does not follow `cd` inside the session.

## Open questions

- Why does the repo name disappear from the status line during multi-choice prompts? Not investigated.

## Outcome

Not done yet.
