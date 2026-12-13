---
name: implement
description: Implement tasks from .scratch/ with modular code and paired tests written together.
disable-model-invocation: true
---

# Implement

Execute one task at a time from `.scratch/<feature-slug>/tasks/`. Write modular code and its paired tests together.

## Process

### 1. Select the task and load the spec

Pick the target task under `.scratch/<feature-slug>/tasks/`, either the one named by the user or the next unblocked task with `Status. pending`. Read both the task file and `../spec.md`.

Check that every task listed under `Blocked by` has `Status. done`. If any blocker is incomplete, report the blockers and stop. State the task title, target modules, and paired tests before editing code.

### 2. Backtrack on spec or task flaws

If exploration, coding, or test design reveals a spec contradiction, a missing 80% core scenario, an unworkable seam, or a bad task split, backtrack at once. Stop implementing, report the conflict with evidence, and tell the user to return to `/lets-talk`, update with `/to-spec`, and re-sync with `/to-tasks`.

Keep behavior faithful to the spec and keep assertions honest. Clarify gaps by backtracking instead of inventing unagreed behavior or weakening tests to pass.

### 3. Write modular code and paired tests together

Build the implementation and every paired test listed in the task together inside the same task. Never defer tests to later tasks:

- **Modularity.** Give each module a single responsibility and a small public interface. Inject collaborators through seams, keep functions focused, and avoid thin pass-through wrappers.
- **Integration and end-to-end tests.** Cover the task's 80% core scenarios across real seams. Mock only external non-deterministic boundaries.
- **Module spec tests.** For each created or modified module, test common usage scenarios through its public interface so tests keep passing after internal refactors.
- **Unit tests.** Write unit tests only on critical paths or critical entities such as functions, structs, and classes. Test only corner cases such as boundaries, invariants, and failure states, and skip unit tests on trivial helpers or duplicate happy paths.

Derive expected test outcomes from `spec.md` or worked examples, independent of the implementation's internal formula.

### 4. Verify and update task status

Run targeted tests while iterating. After the final edit, run the repository's typecheck and lint commands if configured, and run the full test suite. In the task file, check off completed boxes and set `Status. done`.

### 5. Completion criterion

Confirm that all paired tests, typecheck and lint checks, and the full test suite pass after the final edit, and confirm that the task file has `Status. done`. Report a concise summary grouped by modules and the three test tiers, and tell the user to run `/review` next.
