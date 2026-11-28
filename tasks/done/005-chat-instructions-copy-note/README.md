# 005 — Note the chat copy of the global CLAUDE.md in the README

## Context

Claude Desktop and claude.ai do not read `~/.claude/CLAUDE.md`.
On 2026-11-27 the owner pasted a copy of two sections of `claude/.claude/CLAUDE.md` into the Claude account settings: Settings → Your Claude (older layouts: Account) → Instructions.
The copy holds the "Communication" and "Plain technical English" sections.
It drops the lines about commits and task docs, because chat has none.
The exact pasted text is in the `dev-workspace` triage task `ecd1b4-claude-ai-plain-english-preferences`, section "Block to paste".
Nothing in this repo says the copy exists, so a change to those sections would not reach chat.

## Steps

1. README, "What's here": add a two-to-four-line note under the table.
   Say the copy exists, where it is, which sections it mirrors, and to re-paste it from the triage task's block after a change to those sections.
2. Make no change to `CLAUDE.md`, any Stow package, or other README text.
3. Commit with the repo's commit schema. Do not push.

## Verification

- `git diff --stat` shows only `README.md`, `PLAN.md`, and this task.
- The note names both sections, the settings path, and the triage task ID.

## Outcome

Done 2026-11-27. The owner approved closing the task.

- README, "What's here": a note under the table says the chat copy exists, gives the settings path, names the two mirrored sections, and points to the triage task's "Block to paste" for re-pasting. Commit `1e57dcd`.
