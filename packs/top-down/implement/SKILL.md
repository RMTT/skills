---
name: implement
description: Implement tasks from .scratch/ with modular, readable, efficient code, paired tests, and related repository document updates.
disable-model-invocation: true
---

# Implement

Execute one task at a time from `.scratch/<feature-slug>/tasks/`. Write modular, readable, efficient code and its paired tests together, and keep related repository documents up to date.

## Process

### 1. Select the task and load the spec

Pick the target task under `.scratch/<feature-slug>/tasks/`, either the one named by the user or the next unblocked task with `Status. pending`. Read both the task file and `../spec.md`.

Check that every task listed under `Blocked by` has `Status. done`. If any blocker is incomplete, report the blockers and stop. State the task title, target modules, and paired tests before editing code.

### 2. Backtrack on spec or task flaws

If exploration, coding, or test design reveals a spec contradiction, a missing 80% core scenario, an unworkable seam, or a bad task split, backtrack at once. Stop implementing, report the conflict with evidence, and tell the user to return to `/lets-talk`, update with `/to-spec`, and re-sync with `/to-tasks`.

Keep behavior faithful to the spec and keep assertions honest. Clarify gaps by backtracking instead of inventing unagreed behavior or weakening tests to pass.

### 3. Write modular, readable, efficient code and paired tests together

Build the implementation and every paired test listed in the task together inside the same task. Never defer tests to later tasks:

- **Modularity.** Give each module a single responsibility and a small public interface. Inject collaborators through seams, keep functions focused, and avoid thin pass-through wrappers.
- **Readability.** Favor clear, straightforward code over clever tricks, dense expressions, or premature abstractions. Use descriptive, domain-consistent names, keep control flow flat with early returns instead of deep nesting, and follow repository conventions. Write code and tests whose intent is clear without narration, reserving brief comments for non-obvious invariants or why a trade-off exists.
- **Data structures and algorithms.** Choose proper data structures and algorithms to achieve the best time and memory complexity for the task's access patterns and scale. Avoid unnecessary asymptotic overhead, redundant passes, and avoidable allocations or copies (for example, prefer hash lookups over repeated linear scans, and stream or update in place rather than materializing large intermediates). Do not sacrifice readability for micro-optimizations that do not improve complexity.
- **Integration and end-to-end tests.** Cover the task's 80% core scenarios across real seams. Mock only external non-deterministic boundaries.
- **Module spec tests.** For each created or modified module, test common usage scenarios through its public interface so tests keep passing after internal refactors.
- **Unit tests.** Write unit tests only on critical paths or critical entities such as functions, structs, and classes. Test only corner cases such as boundaries, invariants, and failure states, and skip unit tests on trivial helpers or duplicate happy paths.

Derive expected test outcomes from `spec.md` or worked examples, independent of the implementation's internal formula.

### 4. Update related repository documents

Before finishing the task, search the repository for existing documentation affected by your changes and update it to match the implemented behavior. Check relevant files such as `README.md`, package or module READMEs, `docs/`, API or CLI references, configuration guides, examples, and repository guidance files (such as `AGENTS.md`, `CONTRIBUTING.md`, or architecture docs).

Keep updates scoped to documents affected by the task: update descriptions, interfaces, usage examples, configuration, or architecture notes to reflect added, changed, or removed behavior, and avoid creating speculative new docs or rewriting unrelated sections unless the task or repository conventions call for it. Do not treat `.scratch/` artifacts as repository documentation or edit `spec.md` here instead of backtracking.

### 5. Verify and update task status

Run targeted tests while iterating. Before finalizing, review your diff to simplify convoluted control flow, unclear names, or accidental complexity introduced while iterating, and check for suboptimal data structures, avoidable time or memory bottlenecks, or unnecessary allocations. After the final code, test, and documentation edits, run the repository's typecheck, lint, and documentation checks if configured, and run the full test suite. In the task file, check off completed boxes and set `Status. done`.

### 6. Completion criterion

Confirm that all paired tests, typecheck and lint checks, and the full test suite pass after the final edit, that related repository documents have been updated (or verified unaffected), and that the task file has `Status. done`. Report a concise summary grouped by modules, the three test tiers, and updated documents, and tell the user to run `/review` next.
