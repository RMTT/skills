---
name: review
description: "Review changes top-down in four passes: integration and end-to-end tests, module spec tests, unit tests, and implementation."
disable-model-invocation: true
---

# Review

Inspect changes top-down in four passes against `.scratch/<feature-slug>/spec.md`, task files, repository standards, and general code correctness. Check integration and end-to-end tests first, then module spec tests, then unit tests, and finally the implementation.

## Process

### 1. Set the diff scope and load references

Determine the diff range from a user-supplied commit, branch, tag, merge-base against main, or working-tree diff. Ask if the range is ambiguous, and confirm that the diff is non-empty. Load these references:

- The matching `.scratch/<feature-slug>/spec.md` and relevant `.scratch/<feature-slug>/tasks/*.md` files.
- Any repository coding standards documents, such as `AGENTS.md`, `CODING_STANDARDS.md`, or `CONTRIBUTING.md`.

Keep the review read-only unless the user asks you to apply fixes.

### 2. Execute four top-down passes in order

Inspect and evaluate each layer in this exact order before moving to the next:

1. **Integration and end-to-end tests.** Verify coverage of the spec's 80% core scenarios, execution across real seams without over-mocking, flaky assumptions, or tautological assertions, and completeness against the tasks' paired tests.
2. **Module spec tests.** Verify that each created or modified module has spec tests covering its common usage scenarios through its public interface, without coupling to private internals.
3. **Unit tests.** Verify that unit tests focus on critical paths or critical entities such as functions, structs, and classes, and test their corner cases (boundaries, invariants, and failure states, including those exposed by the implementation logic). Flag both missing critical corner cases and noisy unit tests on trivial wrappers or duplicate happy paths.
4. **Implementation.** Evaluate the implementation along four dimensions, checking general correctness and risks even when not explicitly called out in `spec.md`:
   - **Spec fidelity.** Verify compliance with `spec.md` and task acceptance criteria, including missing requirements or unrequested scope.
   - **General logic and correctness.** Verify control flow, state transitions, data invariants, edge cases (null/empty values, boundaries, off-by-one errors, type or encoding mismatches), and error handling.
   - **Engineering risks.** Check concurrency and ordering (race conditions, deadlocks, non-atomicity), resource lifecycle (leaks, unclosed handles, cleanup on failure), security (input validation, injection, auth/permission checks, secret exposure), and obvious performance regressions (unbounded work, redundant I/O, quadratic hot paths).
   - **Modularity and standards.** Check cohesive single-responsibility modules, small interfaces, dependency injection at seams, no oversized files or thin pass-throughs, and adherence to repository standards.

### 3. Assess backtracking

Classify each finding into one of two paths:

- **Code or test fix.** Logic bugs, missed edge cases, engineering risks, modularity or standards issues, and test gaps within the existing spec resolve via `/implement`.
- **Spec or task flaw.** Missing scenarios, unspecified invariants or failure modes, contradictory requirements, flawed module seams, or poor task splits require a backtrack to `/lets-talk`, `/to-spec`, and `/to-tasks`.

### 4. Report format and completion criterion

Present findings in the exact section order below. Ground each finding with file and symbol references and either the matching spec/task item or the concrete failure mode or violated invariant, and separate blockers from suggestions:

```markdown
## 1. Integration and end-to-end tests
## 2. Module spec tests
## 3. Unit tests
## 4. Implementation
## Spec and task issues
## Verdict
- **Decision.** Approve, Request changes via /implement, or Backtrack via /lets-talk.
```
