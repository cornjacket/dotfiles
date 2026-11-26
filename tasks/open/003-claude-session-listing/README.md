# 003 — List running Claude Code sessions from the shell

## Context

The owner wants to check on running Claude Code sessions without asking the leader.
`claude agents --json < /dev/null` prints every active session as a JSON array.
Each item has `pid`, `cwd`, `kind`, `startedAt` (epoch ms), `sessionId`, `name`, and `status`.
`--all` also includes finished background sessions.
Leader child sessions run in a repo inside the workspace; the leader runs at the workspace root.

## Steps

1. In `zsh/.config/zsh/claude.zsh`, next to `claude-leader`, add `claude-sessions [--all]`.
   It prints one line per session in aligned columns: name, kind, status, age (`12m`, `3h`, `2d`), and `cwd` with `$HOME` as `~`.
   Sort by start time.
2. Add `claude-children [name | path]`. It prints the same columns, only for sessions whose `cwd` is strictly inside the workspace.
   Resolve the workspace the same way `claude-leader` does. Print a clear line when there are no children.
3. Add tab completion for `claude-children` like `_claude-leader`.
4. Add a short usage comment above each function.
5. Do not change `claude-leader` or `claude-workspaces`.
6. Commit with the repo's commit schema. Do not push.

## Verification

- `zsh -c 'source zsh/.config/zsh/claude.zsh; claude-sessions; claude-children dev-workspace'` prints aligned rows.
- `claude-children` with no matching sessions prints the "no children" line.
- An unknown workspace name prints an error and returns 1.

## Outcome

Implemented 2026-11-26. Task left open for the owner to close.

- A private helper `_claude-session-rows` formats the rows with `jq` and `column -t`. Both functions use it.
- `claude-children` copies the workspace resolution from `claude-leader`. `claude-leader` did not change.
- `claude-children` reuses `_claude-leader` for tab completion.
- All three verification checks passed. `claude-children` with no argument also works from inside a child repo.
