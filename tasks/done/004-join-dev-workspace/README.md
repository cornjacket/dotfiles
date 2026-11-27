# 004 — Record the move into dev-workspace

## Context

On 2026-11-26 the owner decided that `dotfiles` is in active development and belongs in a workspace.
This replaces the 2026-08-04 decision to keep it out of every workspace.
The leader moved the repo from `~/src/github.com/cornjacket/dotfiles` to `~/src/github.com/cornjacket/dev-workspace/dotfiles`.
The leader used the README move procedure: `stow -D`, move, `stow`, then the `test -e` check.
`add-repo.py` then registered the repo and made a new root `CLAUDE.md` that holds only the commit kernel.
That file is untracked, and the README still says the repo belongs to no workspace.

## Steps

1. Commit the root `CLAUDE.md` as it is. Do not edit between its markers.
2. Check that Stow does not link the root `CLAUDE.md`. It is outside the `claude/` and `zsh/` packages.
3. README: rewrite "This repo belongs to no workspace, on purpose".
   Say it belongs to `dev-workspace` while in active development, and can leave when that ends.
   Keep the "machine config used by every session" reasoning. Say the daily status run now covers it.
4. README: in "Do not move this repo without re-pointing the links", replace the "Near-miss" sentence with a dated line for the 2026-11-26 move.
5. Fix any README path that names the old location.
6. Commit with the repo's commit schema. Do not push.

## Verification

- `stow -n -v -t ~ claude zsh` plans no change, and `~/CLAUDE.md` does not exist.
- `grep -rn 'cornjacket/dotfiles' .` shows no stale local path. GitHub URLs are fine.

## Outcome

Done 2026-11-26. The owner approved closing the task, and decided to leave the 002 Outcome as is.

- Root `CLAUDE.md` committed unchanged. `stow -n -v -t ~ claude zsh` planned no change, and `~/CLAUDE.md` does not exist.
- README: the workspace section now says the repo is in `dev-workspace` and is covered by the daily status run. The move section has a dated line for the 2026-11-26 move.
- `grep -rn 'cornjacket/dotfiles' .` finds no hit in the README. Two hits remain, both history records: the 002 Outcome (the link path at that time) and this task's Context. Neither was changed.
