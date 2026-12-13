---
name: lets-talk
description: Discuss and clarify requirements or revise an existing spec top-down before writing it down.
disable-model-invocation: true
---

# Let's talk

Interview the user top-down across four levels until requirements, modules, seams, and critical corner cases reach a shared understanding.

## Process

### 1. Load context and verify repository facts

If you are revisiting a feature after a backtrack or revision request, read `.scratch/<feature-slug>/spec.md` and every file under `.scratch/<feature-slug>/tasks/` first.

Look up repository facts yourself: existing modules, public interfaces, seams, test frameworks, and domain terms. Dispatch a read-only subagent for broad exploration so your questions to the user ask only about product and design decisions, never repository facts.

### 2. Discuss four levels top-down in rounds

Progress top-down through these four levels, settling higher-level decisions before asking downstream ones:

1. **Problem, goal, and out-of-scope boundaries.** Define why this feature exists and what it excludes.
2. **Core scenarios.** Define the 80% core usage scenarios for end-to-end flows, which establish the integration and end-to-end tests.
3. **Module architecture.** Define the module breakdown, single responsibilities, public interfaces, seams, and common usage scenarios, which establish the module spec tests.
4. **Critical paths and corner cases.** Define critical entities such as functions, structs, classes, and state machines, along with exact boundaries, invariants, and failure states, which establish the unit tests.

Work in rounds over the open decisions whose prerequisites are settled. Ask all open decisions at the current level in one round. Number each question and give a recommended answer phrased so replying "yes" accepts it:

```markdown
1. **Topic.** Decision question and options.
   Recommended: Default choice and brief reason.
```

When you revise an existing spec, name every downstream task or paired test in `.scratch/<feature-slug>/tasks/` that the change invalidates.

### 3. Completion criterion

Stop when all four levels and out-of-scope boundaries have no open decisions and the user confirms shared understanding. Keep this stage to discussion only. Summarize the agreed decisions top-down and tell the user to run `/to-spec`.
