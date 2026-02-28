---
name: pre-dev
description: Pre-development protocol. Run this BEFORE implementing any feature or fix. Reads the codebase, maps impact, finds reusable solutions, creates test plan, and documents everything in the daily report. Usage: /pre-dev <feature or task description>
argument-hint: "<feature or task description>"
---

## Pre-Development Protocol

Task: **$ARGUMENTS**

Execute this protocol directly in Codex for "$ARGUMENTS".
Use `../../references/agents/pre-dev.md` as the detailed checklist during execution.

1. **Understand the goal** — Read DESIGN_SPEC.md, define the exact task and Definition of Done
2. **Read the codebase** — Every file in the affected area, all callers, all tests
3. **Search for reusable solutions** — What already exists that solves part of this?
4. **Hard rules check** — Which HR-XXX rules (AGENTS.md §1) are involved?
5. **Impact map** — Which files change? What cascades? What's safe?
6. **Test plan** — Unit tests + integration tests + hard rule tests + regression tests (before writing code)
7. **Daily report entry** — Document the plan in `docs/reports/YYYY-MM-DD.md`

Return a complete PRE-DEV REPORT before any implementation begins.

**Do not write any implementation code until the protocol returns READY TO IMPLEMENT: YES.**

Current date context: !`date +%Y-%m-%d`
Current branch: !`git branch --show-current`
Recent changes: !`git log --oneline -5`
