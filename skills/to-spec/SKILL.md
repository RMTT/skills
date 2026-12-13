---
name: to-spec
description: Synthesize the agreed discussion into a structured spec document under .scratch/.
disable-model-invocation: true
---

# To spec

Synthesize the agreed top-down discussion and repository context into a spec document under `.scratch/`.

## Process

### 1. Check readiness and backtrack if needed

Synthesize from the conversation, repository context, and any existing `.scratch/<feature-slug>/spec.md`. Do not start a fresh interview here.

If any core decision is unresolved or conflicts with repository facts, backtrack at once. This includes the 80% core scenarios, module interfaces, seams, critical corner cases, and out-of-scope bounds. Stop, list the gap or conflict, and tell the user to return to `/lets-talk`.

### 2. Select the spec path

Use the path the user supplied, the existing spec path when revising, or `.scratch/<feature-slug>/spec.md` with a short kebab-case `<feature-slug>`.

### 3. Write or update the spec

Follow the template structure below. Keep the module architecture section focused on contracts rather than volatile file paths or full implementations. Include a short type shape, state table, or signature only when prose is less precise.

```markdown
# Feature title

## Problem and goal
User or system problem and clear goal.

## Core scenarios
1. End-to-end or integration scenario covering primary usage in the 80% flows.

## Module architecture
### Module name
- **Responsibility.** Single cohesive responsibility.
- **Interface and seam.** Public interface, inputs and outputs, error contract, and seam for testing or swapping.
- **Collaborators.** Other modules or external adapters.
- **Common scenarios.**
  - Common usage scenario to cover in module spec tests.

## Critical paths and corner cases
- **Critical path or entity.** Name the function, struct, or class.
  - Boundary, invariant, or error case.

## Out of scope
- Explicit exclusions.
```

When you revise an existing spec, add a `## Revision notes` section. List what changed and name each task file under `.scratch/<feature-slug>/tasks/` that `/to-tasks` must re-sync.

### 4. Completion criterion

Write or update the spec file using only agreed decisions and verified repository facts. Report the file path and summarize the core scenarios, modules, and critical corner cases. Tell the user they may review the file, run `/lets-talk` to revise, or run `/to-tasks` when ready.
