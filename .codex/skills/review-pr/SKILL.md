---
name: review-pr
description: Reviews the current branch diff against master for this project. Checks commit messages, file scope, coding principles, and regression risk. Use before git push or when asked to review recent changes.
argument-hint: "[base_branch]"
---

## PR Review

Base branch: **${0:-master}**

Run the PR review directly in Codex for all changes from `${0:-master}` to `HEAD`.
Use `../../references/agents/pr-reviewer.md` as the detailed review protocol.

Review checklist:
1. Commit messages (conventional commits: `feat(<scope>): <description>` / `fix(<scope>): <description>`)
2. Scopes: auth, patient, appointment, encounter, triage, queue, ehr, prescription, exam, billing, notification
3. Files changed vs allowed scope per AGENTS.md §6
4. Code quality per AGENTS.md §3 (OOP backend, functional frontend, naming conventions, Joi/Zod validation)
5. Security per AGENTS.md §4 (LGPD, RBAC, audit trail)
6. Impact and regression risk

Use `gh` CLI when available for GitHub integration.

Current branch context from git:
- Branch: !`git branch --show-current`
- Commits ahead: !`git log ${0:-master}...HEAD --oneline`
- Files changed: !`git diff ${0:-master}...HEAD --name-only`

Return verdict: APPROVE | REQUEST CHANGES | BLOCK
