# Claude Code shell config. Sourced from ~/.zshrc via ~/.config/zsh/claude.zsh (a symlink to this file).

# Claude Code without permission prompts ("YOLO mode") — use in throwaway dirs/containers
alias claude-yolo='claude --dangerously-skip-permissions'

# List git-workspaces: repos at ~/src/<host>/<org>/<repo> that have .workspace/config.yml.
claude-workspaces() {
  local f
  for f in $HOME/src/*/*/*/.workspace/config.yml(N); do print -r -- ${f:h:h}; done
}

# Status sweep across every git-workspace, using each workspace's own registry.
# Usage: workspaces-status [-v]   (-v: the detailed view of each workspace's status)
# Runs every workspace even after one with pending work; returns 1 if any had pending work.
workspaces-status() {
  local ws rc=0
  local -a args
  [[ $1 == -v ]] && args=(ARGS=-v)
  for ws in ${(f)"$(claude-workspaces)"}; do
    print -P "%B== ${ws:t}%b"
    make -C "$ws" --no-print-directory status $args || rc=1
  done
  return $rc
}

# Leader session for a git-workspace: rooted at the workspace root, named, auto mode.
# Usage: claude-leader [name | path] [extra claude args]
#   no arg -> the git-workspace that contains $PWD (walks up to .workspace/config.yml)
#   name   -> the workspace of that name from claude-workspaces
#   path   -> that directory
# e.g. claude-leader --continue | claude-leader personal-workspace | claude-leader ~/src/x/ws
claude-leader() {
  local root
  if [[ -n $1 && $1 != -* ]]; then
    if [[ $1 == */* ]]; then
      root=$1
    else
      local -a hits=(${(M)${(f)"$(claude-workspaces)"}:#*/$1})
      (( $#hits == 1 )) || { echo "claude-leader: '$1' matches ${#hits} workspaces; run claude-workspaces" >&2; return 1; }
      root=$hits[1]
    fi
    shift
  else
    root=$PWD
    while [[ $root != / && ! -f $root/.workspace/config.yml ]]; do root=${root:h}; done
  fi
  [[ -f $root/.workspace/config.yml ]] || { echo "claude-leader: no git-workspace at $root" >&2; return 1; }
  cd "$root" && claude -n "leader:${root:t}" --permission-mode auto "$@"
}

# Tab-complete workspace names for claude-leader.
_claude-leader() { compadd -- ${${(f)"$(claude-workspaces)"}:t} }
(( $+functions[compdef] )) && compdef _claude-leader claude-leader

# Print `claude agents --json` (on stdin) as aligned rows, sorted by start time.
# Usage: _claude-session-rows [dir]   dir -> only sessions whose cwd is strictly inside dir
# Prints nothing (not even the header) when no session matches.
_claude-session-rows() {
  local rows
  rows=$(/usr/bin/jq -r --arg home "$HOME" --arg dir "${1%/}" '
    (now) as $now
    | map(select($dir == "" or (.cwd | startswith($dir + "/"))))
    | sort_by(.startedAt) | .[]
    | (($now - .startedAt / 1000) | floor | if . < 0 then 0 else . end) as $s
    | (if $s < 3600 then "\($s / 60 | floor)m"
       elif $s < 86400 then "\($s / 3600 | floor)h"
       else "\($s / 86400 | floor)d" end) as $age
    | (if .cwd == $home or (.cwd | startswith($home + "/"))
       then "~" + .cwd[($home | length):] else .cwd end) as $cwd
    | [.name // "-", .kind // "-", .status // "-", $age, $cwd] | @tsv') || return 1
  [[ -n $rows ]] || return 0
  { print -r -- $'NAME\tKIND\tSTATUS\tAGE\tCWD'; print -r -- $rows } | column -t -s $'\t'
}

# List running Claude Code sessions (interactive and claude -p), oldest first.
# Usage: claude-sessions [--all]   --all -> also finished background sessions
claude-sessions() {
  local out
  out=$(claude agents --json "$@" < /dev/null | _claude-session-rows) || return 1
  [[ -n $out ]] && print -r -- $out || echo "claude-sessions: no sessions"
}

# List child sessions of a git-workspace: cwd strictly inside it (the root itself is the leader).
# Usage: claude-children [name | path]   resolves the workspace like claude-leader
#   no arg -> the git-workspace that contains $PWD
#   name   -> the workspace of that name from claude-workspaces
#   path   -> that directory
claude-children() {
  local root
  if [[ -n $1 ]]; then
    if [[ $1 == */* ]]; then
      root=$1
    else
      local -a hits=(${(M)${(f)"$(claude-workspaces)"}:#*/$1})
      (( $#hits == 1 )) || { echo "claude-children: '$1' matches ${#hits} workspaces; run claude-workspaces" >&2; return 1; }
      root=$hits[1]
    fi
  else
    root=$PWD
    while [[ $root != / && ! -f $root/.workspace/config.yml ]]; do root=${root:h}; done
  fi
  [[ -f $root/.workspace/config.yml ]] || { echo "claude-children: no git-workspace at $root" >&2; return 1; }
  root=${root:A}
  local out
  out=$(claude agents --json < /dev/null | _claude-session-rows "$root") || return 1
  [[ -n $out ]] && print -r -- $out || echo "claude-children: no child sessions in ${root/#$HOME/~}"
}
(( $+functions[compdef] )) && compdef _claude-leader claude-children
