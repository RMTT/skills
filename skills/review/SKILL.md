---
name: review
description: "Review changes top-down in four passes: integration and end-to-end tests, module spec tests, unit tests, and implementation."
disable-model-invocation: true
---

# Review

Inspect changes top-down in four passes against `.scratch/<feature-slug>/spec.md`, task files, and repository standards. Check integration and end-to-end tests first, then module spec tests, then unit tests, and finally the implementation.

## Process

### 1. Set the diff scope and load references

Determine the diff range from a user-supplied commit, branch, tag, merge-base against main, or working-tree diff. Ask if the range is ambiguous, and confirm that the diff is non-empty. Load these references:

- The matching `.scratch/<feature-slug>/spec.md` and relevant `.scratch/<feature-slug>/tasks/*.md` files.
- Any repository coding standards documents, such as `AGENTS.md`, `CODING_STANDARDS.md`, or `CONTRIBUTING.md`.

Keep the review read-only unless the user asks you to apply fixes.

### 2. Execute four top-down passes in order

Inspect and evaluate each layer in this exact order before moving to the next:

1. **Integration and end-to-end tests.** Verify coverage of the spec's 80% core scenarios, execution across real seams without over-mocking or tautological assertions, and completeness against the tasks' paired tests.
2. **Module spec tests.** Verify that each created or modified module has spec tests covering its common usage scenarios through its public interface, without coupling to private internals.
3. **Unit tests.** Verify that unit tests focus on critical paths or critical entities such as functions, structs, and classes, and test their corner cases. Flag both missing critical corner cases and noisy unit tests on trivial wrappers or duplicate happy paths.
4. **Implementation.** Verify fidelity to `spec.md` and task acceptance criteria, including missing requirements or unrequested scope. Check modularity: cohesive single-responsibility modules, small interfaces, dependency injection at seams, and no oversized files or thin pass-throughs. Also check error handling and repository standards.

### 3. Assess backtracking

Classify each finding into one of two paths:

- **Code or test fix.** Resolve via `/implement`.
- **Spec or task flaw.** Missing scenarios, contradictory requirements, flawed module seams, or poor task splits require a backtrack to `/lets-talk`, `/to-spec`, and `/to-tasks`.

### 4. Report format and completion criterion

Present findings in the exact section order below. Ground each finding with file and symbol references and the matching spec or task item, and separate blockers from suggestions:

```markdown
## 1. Integration and end-to-end tests
## 2. Module spec tests
## 3. Unit tests
## 4. Implementation
## Spec and task issues
## Verdict
- **Decision.** Approve, Request changes via /implement, or Backtrack via /lets-talk.
```
