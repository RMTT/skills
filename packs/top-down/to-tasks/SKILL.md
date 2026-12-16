---
name: to-tasks
description: Break a spec in .scratch/ into ordered, test-paired task files.
disable-model-invocation: true
---

# To tasks

Break `.scratch/<feature-slug>/spec.md` top-down into ordered, modular tasks with paired tests across all three test tiers.

## Process

### 1. Load the spec and verify feasibility

Read `.scratch/<feature-slug>/spec.md`. Use the path the user passed or the active spec under `.scratch/`, and ask if multiple specs exist. Inspect the relevant repository areas to align tasks with real seams and existing test tooling.

If the spec has contradictions, missing module interfaces, ambiguous 80% core scenarios, or untestable requirements, backtrack at once. Stop, cite the spec defects, and tell the user to return to `/lets-talk` and then run `/to-spec`.

### 2. Draft ordered, modular tasks with paired tests

Decompose the spec into small, cohesive tasks sized for one focused implementation pass, ordered by dependency. Keep responsibilities separated by module instead of mixing unrelated modules into one task.

Assign paired tests to every task across all three tiers. Write `None. <reason>` when a tier does not apply to that task:

- **Integration and end-to-end tests.** State which 80% core scenarios from the spec this task implements end-to-end across real seams.
- **Module spec tests.** State the common usage scenarios verified through each touched module's public interface.
- **Unit tests.** State the corner cases, such as boundaries, invariants, and error states, for critical paths or critical entities touched by this task.

Check coverage before moving on. Confirm that at least one task covers every core scenario, every module, and every critical corner case in `spec.md`.

### 3. Confirm the breakdown with the user

Present a numbered list with each task's ID, title, blockers, modules, and paired tests summary. Ask the user to confirm task granularity, dependency order, and test allocation before you write files.

### 4. Write task files

Write one file per task under `.scratch/<feature-slug>/tasks/<NN>-<slug>.md`, numbered `01`, `02`, and upward in dependency order:

```markdown
# 01: Task title

- **Spec.** ../spec.md
- **Status.** pending
- **Blocked by.** None, or list blocking task numbers and titles.

## Goal
Focused deliverable and scope.

## Modules and interfaces
- **Module name.** Responsibility and public interface or seam touched.

## Paired tests
### Integration and end-to-end tests
- [ ] Core 80% scenario, or `None. <reason>`.

### Module spec tests
- [ ] Common module scenario, or `None. <reason>`.

### Unit tests
- [ ] Critical entity and corner case, or `None. <reason>`.

## Acceptance criteria
- [ ] Modular implementation matches spec interfaces.
- [ ] All paired tests above are implemented and passing alongside the code.
```

When regenerating after a spec revision, update affected tasks, mark superseded tasks as superseded, and keep `Status. done` on unaffected completed tasks.

### 5. Completion criterion

Confirm that tasks cover every spec requirement and corner case, the user approved the breakdown, and all task files exist under `.scratch/<feature-slug>/tasks/`. Tell the user to run `/implement` next.
