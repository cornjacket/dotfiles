# 007 — Status sweep across every git-workspace

## Context

The untracked script `~/src/github.com/cornjacket/git-status.sh` shows uncommitted and unpushed work.
It scans directories two levels deep.
So it silently misses repos that a workspace registers at other depths, for example `create-ai-builder/main`.
`make status` in a workspace reads that workspace's own registry instead.
A shell function `workspaces-status` runs `make status` in every git-workspace, so one command covers them all.
It replaces `git-status.sh`. The owner removes that script; this task does not touch it.

## Steps

1. In `zsh/.config/zsh/claude.zsh`, add `workspaces-status` after `claude-workspaces`, with a comment in the file's style.
   It loops over `claude-workspaces` and runs `make -C <ws> --no-print-directory status` under a bold header per workspace.
   `make status` exits non-zero when a workspace has pending work. The loop still runs every workspace.
   The function returns 1 if any workspace had pending work, else 0.
2. Support `workspaces-status -v`: pass the workspace Makefile's verbose option.
   The Makefile passes options to `status.py` through `ARGS`, so `-v` becomes `ARGS=-v`.
3. README.md: name `workspaces-status` in the `claude.zsh` row of "What's here".
4. `cornjacket/src/github.com/cornjacket/CLAUDE.md` (task 006, committed): add the bullet
   "- See uncommitted and unpushed work in every workspace with `workspaces-status`."
5. Commit with the repo's commit schema. Do not push.

Out of scope: deleting or changing `git-status.sh`, any workspace Makefile or machinery, and the `create-ai-builder` worktrees.

## Verification

- `zsh -ic 'workspaces-status; echo exit=$?'` prints a header and a status table for brain-workspace, dev-workspace, and personal-workspace.
- The run does not stop after a workspace with pending work.
- The exit status is 1 if any table shows pending work, else 0.
- `zsh -ic 'workspaces-status -v'` prints the detailed view for each workspace.

## Outcome

(Filled in when done.)
