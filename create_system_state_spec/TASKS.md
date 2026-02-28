# TASKS

## Context

This file was generated from SPEC.md and IMPLEMENTATION_PLAN.md. It defines functional slices for the Ralph Loop execution to build the `specs/system/SYSTEM_STATE.md` document incrementally and factually.

É DE SUMA IMPORTANCIA QUE O SYSTEM_STATE_EVIDENCE_INDEX CONTENHA TODA A HIERARQUIA DOS DOCUMENTOS, PRINCIPALMENTE DO DIRETÓRIO APP/. PRECISA SE APROFUNDAR ATÉ A ÚLTIMA CAMADA DE ARQUIVOS DENTRO DA ÁRVORE DE DOCUMENTOS E FLUXOS.

---

## GOLDEN RULES FOR TASK COMPLETION

1.  **Fact-Check Everything**: Never write a description based on "guess". You MUST run `ls`, `cat`, or `grep` to verify the file/folder exists before documenting it.
2.  **Recursive Depth**: For repository mapping tasks, "Done" means you have listed *all* relevant files in the `EVIDENCE_INDEX`, not just top-level folders. Drill down until you hit code files.
3.  **No Hallucinations**: If a command fails (e.g., file not found), do NOT invent the content. Mark it as `UNKNOWN` or `MISSING` in the document.

---

## Task List

### TASK-001

**category**: docs
**description**: Create the scaffold for the `SYSTEM_STATE` documentation and auxiliary tracking files to prepare the loop. This involves creating the main detailed structure in `specs/system/SYSTEM_STATE.md` (with empty headers) and the tracking files `SYSTEM_STATE_PROGRESS.md` and `SYSTEM_STATE_EVIDENCE_INDEX.md`.
**definition_of_done**: The files `specs/system/SYSTEM_STATE.md`, `specs/system/SYSTEM_STATE_PROGRESS.md`, and `specs/system/SYSTEM_STATE_EVIDENCE_INDEX.md` exist, assume the correct initial structure/headers as per SPEC, and are accessible. 
**validation_steps**:
* [x] Verify file existence of `specs/system/SYSTEM_STATE.md`
* [x] Verify file existence of `specs/system/SYSTEM_STATE_PROGRESS.md`
* [x] Verify file existence of `specs/system/SYSTEM_STATE_EVIDENCE_INDEX.md`
* [x] Check that `SYSTEM_STATE.md` contains the required section headers.
**passes**: true

---

### TASK-002

**category**: docs
**description**: Perform a macro scan of the repository to obtain a high-level inventory of directories and packages. Populate the "Repository Map" section in `SYSTEM_STATE.md` with a table of "Folder -> Responsibility" and list the main directories (level 2-3).
**definition_of_done**: The "Repository Map" section in `SYSTEM_STATE.md` is populated with the main directories and their observed responsibilities. Evidences are registered in `SYSTEM_STATE_EVIDENCE_INDEX.md`.
**validation_steps**:
* [x] Run `tree` or list command to verify directory structure.
* [x] Check `SYSTEM_STATE.md` for the presence of the repository map table.
* [x] Verify that main directories are listed with descriptions.
**passes**: true

---

### TASK-003

**category**: docs
**description**: Document the technology stack, dependencies, runtime environment, and execution commands. Identify build files (e.g., pyproject.toml, Dockerfile), canonical commands (run, test, lint), and environment details.
**definition_of_done**: The "Tech stack and runtime" section in `SYSTEM_STATE.md` is fully populated, including language versions, frameworks, and commands. Commands are documented or marked as UNKNOWN/NOT_FOUND.
**validation_steps**:
* [x] Verify `SYSTEM_STATE.md` contains accurate info on Node.js version, dependency manager, and frameworks.
* [x] Verify execution commands are listed with evidence (paths to scripts or configs).
**passes**: true

---

### TASK-004

**category**: docs
**description**: Map the CI/CD pipelines and quality gates. Identify workflows, jobs (lint/test/build), artifacts, and triggers (PR, push) by inspecting `.github`, `bitbucket-pipelines.yml`, or similar.
**definition_of_done**: CI/CD workflows and quality gates are described in `SYSTEM_STATE.md` with references to configuration files.
**validation_steps**:
* [x] Open `SYSTEM_STATE.md` and verify the CI/CD section.
* [x] Check that workflow file paths are cited as evidence.
**passes**: true

---

### TASK-005

**category**: docs
**description**: Identify entrypoints and the macro architecture (services, CLIs, jobs). Find `main` files, server handlers, and describe components and their high-level connections. Create a simple flow description.
**definition_of_done**: The "Current Architecture" section in `SYSTEM_STATE.md` is populated with main components, entrypoints, and at least one primary flow description.
**validation_steps**:
* [x] Verify entrypoints (e.g., `main.py`) are cited in `SYSTEM_STATE.md`.
* [x] Check for a description of components and their interactions.
**passes**: true

---

### TASK-006

**category**: docs
**description**: Map data structures and interface contracts (request/context/input/output). Identify DTOs, schemas, validators, serialization methods, and data formats (JSON, YAML, etc.).
**definition_of_done**: The "Contracts and Data Models" section is populated with identified structures, referencing specific files/symbols.
**validation_steps**:
* [x] Verify that key data structures/schemas are listed in `SYSTEM_STATE.md`.
* [x] Check that file paths to these definitions are provided.
**passes**: true

---

### TASK-007

**category**: docs
**description**: Map persistence layers and external integrations. Identify Databases, migrations, ORMs, repositories, caches, queues, and external service configurations.
**definition_of_done**: "Persistence" and "External Integrations" sections are populated. A list of integrations with evidence (libs, config files) is present.
**validation_steps**:
* [x] Check `SYSTEM_STATE.md` for specific DB/Cache technologies.
* [x] Verify that external services are listed with their configuration sources.
**passes**: true

---

### TASK-008

**category**: docs
**description**: Document the testing strategy, fixtures, and reproducibility. Map unit/integration/e2e folders, identify fixtures/snapshots/golden files, and how to execute tests.
**definition_of_done**: The "Tests and Quality" section is populated. Evidence of golden files/snapshots is recorded (or marked as not found).
**validation_steps**:
* [x] Verify test directories and types are listed in `SYSTEM_STATE.md`.
* [x] Check for mention of test commands and fixture locations.
**passes**: true

---

### TASK-009

**category**: docs
**description**: Map observability, logging, auditing, and security mechanisms. Document logging libs, metrics/tracing, audit trails, and security configurations (auth, secrets).
**definition_of_done**: The "Observability and Audit" section is populated with evidence or marked UNKNOWN. Security mechanisms are described without exposing secrets.
**validation_steps**:
* [x] Verify `SYSTEM_STATE.md` describes the logging and audit setup.
* [x] Check that config files for security/auth are referenced.
**passes**: true

---

### TASK-010

**category**: docs
**description**: Identify hotspots and extension points. Map registries, hooks, plugin interfaces, and highly coupled or central modules.
**definition_of_done**: "Extension Points and Hotspots" section is populated. Evidence of registries or hooks is provided.
**validation_steps**:
* [x] Check `SYSTEM_STATE.md` for identified hotspots and extension mechanisms.
* [x] Verify cross-references to relevant files.
**passes**: true

---

### TASK-011

**category**: docs
**description**: Consolidate UNKNOWNs and formulate objective questions. Review the document, collect all UNKNOWNs, and for each, define why it is unknown and how to discover it.
**definition_of_done**: The "UNKNOWNs" section lists specific questions with discovery plans. `SYSTEM_STATE_PROGRESS.md` is updated.
**validation_steps**:
* [x] Verify that `SYSTEM_STATE.md` has a consolidated list of UNKNOWNs.
* [x] Check that each UNKNOWN has a "how to discover" suggestion.
**passes**: true

---

### TASK-012

**category**: docs
**description**: Final consistency review and Definition of Done check. Clean up redundancies, standardize terms, and ensure no future design is included.
**definition_of_done**: The `SYSTEM_STATE.md` meets the SPEC Definition of Done: legible, traceable, factual, and strictly describing current state.
**validation_steps**:
* [x] Read `SYSTEM_STATE.md` to ensure no "future/target" state is described.
* [x] Verify all sections have content or appropriate UNKNOWN markers.
**passes**: true

IMPORTANTE:
Os documentos de especificação desta tarefa está somente no diretório create_system_state_spec/, qualquer outro documento de especificação fora desse diretório precisa ser ignorado.