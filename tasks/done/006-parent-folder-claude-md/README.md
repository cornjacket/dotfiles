# 006 — Track a CLAUDE.md for the cornjacket parent folder

## Context

`~/src/github.com/cornjacket/` holds the git-workspaces. It is not a repo or a workspace itself.
Today that folder has no `CLAUDE.md`.
A session opened there loads only the global rules, so nothing stops it from editing repos directly.
A small `CLAUDE.md` there tells the session to start a workspace leader instead.
This repo tracks it as a new Stow package, `cornjacket/`, like `claude/` and `zsh/`.

## Steps

1. Make the Stow package `cornjacket/` with the file at its `~`-relative path:
   `cornjacket/src/github.com/cornjacket/CLAUDE.md`. Exact content:

   ```markdown
   # CLAUDE.md — cornjacket (parent folder)

   <!-- Tracked in dotfiles, package `cornjacket/`. Edit it there, not here. -->

   This folder is not a repo or a git-workspace. It only holds the workspaces.

   - Do not edit files, commit, or run builds from a session rooted here.
   - List the workspaces with `claude-workspaces`.
   - To work on a workspace or its repos, start its leader: `claude-leader <name>`.
   - For deep work in one repo, open a session rooted in that repo.
   ```

   Do not add a list of workspaces or repos. That list goes stale; `claude-workspaces` is live.
2. Link it from the repo root: `stow -t ~ cornjacket`.
   Stow must link the file only. It must not fold `~/src` or `~/src/github.com` into a symlink.
   If Stow folds a directory or reports a conflict, stop and report. Do not force it.
3. README.md, in the existing style:
   - Add a "What's here" row for `cornjacket/src/github.com/cornjacket/CLAUDE.md`.
   - Add `cornjacket` to every `stow` command that lists the packages:
     setup, and the move procedure (`stow -t ~ claude zsh` and `stow -D -t ~ claude zsh`).
4. Commit with the repo's commit schema. Do not push.

Out of scope: any other file in `~/src/github.com/cornjacket/` (for example `git-status.sh`), and any change to the workspaces.

## Verification

- `readlink ~/src/github.com/cornjacket/CLAUDE.md` points into `dotfiles/cornjacket/`.
- `test -e ~/src/github.com/cornjacket/CLAUDE.md` passes.
- `~/src`, `~/src/github.com`, and `~/src/github.com/cornjacket` are still real directories, not symlinks.
- `grep -n 'stow ' README.md` shows `cornjacket` in every command that lists the packages.

## Outcome

Done 2026-11-28. The owner approved closing the task.

- Task opened in commit `7c8e1cb`.
- New Stow package `cornjacket/` links `~/src/github.com/cornjacket/CLAUDE.md`. The file tells a session there to start a workspace leader, not edit. The README gained the "What's here" row and `cornjacket` in every `stow` command. Commit `ed163d9`.
- README, "Already moved without step 1?": the dead-link cleanup gained a second `find` line for `~/src/github.com/cornjacket` with `-maxdepth 1`. It removes a dead parent-folder `CLAUDE.md` and never searches the workspaces. Commit `6e083b0`.
