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

Work in rounds over the open decisions whose prerequisites are settled, using your interactive ask-question tool (such as `ask_question`, `AskUserQuestion`, or `request_user_input`) to interact with the user:

- **Batch each round.** Ask the open decisions at the current level together in one tool call; split into consecutive calls only if the tool caps questions per call.
- **Give concrete options with a recommendation.** Frame each decision with clear choices, putting the recommended option first, labeled `(Recommended)`, with a brief reason. Use multi-select when choices are not mutually exclusive, and rely on the tool's built-in custom/other input when provided rather than adding a manual "Other" option.
- **Share brief context alongside questions.** Before calling the tool, concisely state any relevant repository facts or decisions settled so far when needed to frame the choices.
- **Fallback.** Only fall back to numbered plain-text questions with a recommended default if no ask-question tool is available in your environment.

When you revise an existing spec, name every downstream task or paired test in `.scratch/<feature-slug>/tasks/` that the change invalidates.

### 3. Completion criterion

When all four levels and out-of-scope boundaries have no open decisions, summarize the agreed decisions top-down and use the ask-question tool (or plain text if unavailable) to confirm shared understanding or identify anything to revise. Keep this stage to discussion only. Once the user confirms, stop and tell the user to run `/to-spec`.
