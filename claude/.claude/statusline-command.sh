#!/bin/bash
# Claude Code status line
# Shows: model · <workspace>/<repo> [subpath] ⎇ branch[*] · context window usage
#
# WHY the repo is rendered as <parent>/<repo> and not just basename(cwd):
# repos here live INSIDE workspace wrappers (cornjacket/dev-workspace/<repo>),
# and worktrees are checked out at <repo>/<branch-name>. A bare basename is
# ambiguous in both cases — it renders "create-git-workspace" identically
# whether that is the session root or a sibling, and renders a worktree as
# "main". The parent segment is what makes the answer unambiguous at a glance.

input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // "unknown"')
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')

# --- location -------------------------------------------------------------
loc=""
branch=""
dirty=""
if [ -n "$cwd" ] && [ -d "$cwd" ]; then
  # Worktree-safe: --show-toplevel resolves a linked worktree to its own root.
  root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)
  if [ -n "$root" ]; then
    parent=$(basename "$(dirname "$root")")
    repo=$(basename "$root")
    loc="${parent}/${repo}"
    # Where you are INSIDE the repo, when that is not the root. Truncated to the
    # last segment: the point is "not at the top", not the full path.
    if [ "$cwd" != "$root" ]; then
      loc="${loc}…/$(basename "$cwd")"
    fi
    branch=$(git -C "$cwd" rev-parse --abbrev-ref HEAD 2>/dev/null)
    [ "$branch" = "HEAD" ] && branch="detached"
    # -uno: untracked files are excluded so the marker means "tracked work in
    # flight", not "there is a build artifact somewhere". Also keeps this fast,
    # since the status line re-renders constantly.
    if [ -n "$(git -C "$cwd" status --porcelain -uno 2>/dev/null | head -c 1)" ]; then
      dirty="*"
    fi
  else
    loc=$(basename "$cwd")   # not a git repo — say where we are anyway
  fi
fi

# --- context window -------------------------------------------------------
total_input=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
ctx_size=$(echo "$input" | jq -r '.context_window.context_window_size // empty')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

ctx_str=""
if [ -n "$total_input" ] && [ -n "$ctx_size" ]; then
  fmt_tokens() {
    local n="$1"
    if [ "$n" -ge 1000 ] 2>/dev/null; then
      awk -v n="$n" 'BEGIN { printf "%.1fk", n/1000 }'
    else
      echo "$n"
    fi
  }
  used_fmt=$(fmt_tokens "$total_input")
  size_fmt=$(fmt_tokens "$ctx_size")
  if [ -n "$used_pct" ]; then
    pct_fmt=$(awk -v p="$used_pct" 'BEGIN { printf "%.0f", p }')
    ctx_str="${used_fmt}/${size_fmt} tokens (${pct_fmt}%)"
  else
    ctx_str="${used_fmt}/${size_fmt} tokens"
  fi
fi

# --- render ---------------------------------------------------------------
DIM='\033[2m'
RESET='\033[0m'
BOLDCYAN='\033[1;36m'
GREEN='\033[2;32m'
YELLOW='\033[2;33m'
ORANGE='\033[0;33m'

out="${DIM}[${model}]${RESET}"
# The location is the one thing worth being BRIGHT. Everything else on this line
# is ambient; this is the field that answers "am I about to edit the wrong repo".
[ -n "$loc" ] && out="${out} ${BOLDCYAN}${loc}${RESET}"
if [ -n "$branch" ]; then
  if [ -n "$dirty" ]; then
    out="${out} ${ORANGE}⎇ ${branch}*${RESET}"
  else
    out="${out} ${GREEN}⎇ ${branch}${RESET}"
  fi
fi
[ -n "$ctx_str" ] && out="${out} ${YELLOW}${ctx_str}${RESET}"

printf "%b" "$out"
