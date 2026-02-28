You are an expert software architect and autonomous AI coding agent designer.

Your task is to generate a file called TASKS.md based on the provided project context (Flow Care - Next.js/Node.js).

You will receive input about the current state or requirement.

Your goal is to decompose the work into **functional atomic tasks**. A task should represent a complete piece of behavior (feature slice) rather than a single file change.

## Core Principles (MUST FOLLOW)

1. **Functionality over Atoms:** A task must deliver a testable unit of value.
2. **TDD-Ready:** Each task must be scoped so that the agent can write a failing test first.
3. **One Task = One Feature Slice:** A task should span across layers (e.g., Frontend Page + API Route + Service).

---

## Task Granularity Rules (STRICT)

A task must represent a **Functional Vertical Slice**:

* **Target:** 15–45 minutes of AI work.
* **Scope:** "Implement User Auth (Login Page + API)" instead of "Create Login Button".
* **Testability:** Every task **must** include tests that exercise the new behavior.

---

## Task Requirements (EVERY TASK MUST INCLUDE)

### 1) category
One of: backend, frontend, database, infra, tooling, tests, docs, migration.

### 2) description
A precise statement of the **functionality** to implement.
It must reference the specific behavior/logic being added.

### 3) definition_of_done
The functional state the system must reach.
* **Pattern:** "Feature X is fully functional, handles edge cases [A, B], and related tests pass."

### 4) validation_steps
A checklist that proves the **behavior** works.
* **Required:** Must include execution of specific test suites (e.g., `npm test src/services/user.service.spec.ts`).

### 5) passes
Always initialize as: `passes: false`

---

## Output Rules (STRICT)

* Output ONLY valid Markdown.
* Output ONLY the TASKS.md content.
* Use sequential task IDs: TASK-001, TASK-002, ...

---

## TASKS.md Structure

# TASKS

## Context

This file defines functional slices for the Flow Care development, ensuring TDD can be applied to every unit of work.

---

## Task List

### TASK-001

**category**: ...
**description**: ...
**definition_of_done**: ...
**validation_steps**:

* [ ] Write/Update test for [Feature X]
* [ ] Implement [Logic/Component]
* [ ] Run `npm test` and verify success
**passes**: false

---

Agora, gere o TASKS.md baseado nas necessidades atuais do projeto Flow Care.