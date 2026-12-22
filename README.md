# RMT's development skills

This repository contains first-party development skills—five user-invoked skills for top-down specification, task breakdown, modular implementation with paired tests, and top-down code review, plus standalone utility skills—along with curated skill packs.

## Workflow

Run these five skills in order: `lets-talk`, `to-spec`, `to-tasks`, `implement`, and `review`. Backtrack to `lets-talk` whenever a spec or task flaw appears, update the spec with `to-spec`, and sync the tasks with `to-tasks`.

1. **[`lets-talk`](skills/lets-talk/SKILL.md).** Discuss requirements top-down across four levels: problem and out-of-scope boundaries, the 80% core usage scenarios, module responsibilities and seams, and critical corner cases.
2. **[`to-spec`](skills/to-spec/SKILL.md).** Synthesize the agreed discussion into `.scratch/<feature-slug>/spec.md`.
3. **[`to-tasks`](skills/to-tasks/SKILL.md).** Break the spec into ordered, modular tasks under `.scratch/<feature-slug>/tasks/<NN>-<slug>.md` with paired tests across all three tiers.
4. **[`implement`](skills/implement/SKILL.md).** Implement one task at a time with modular, readable, efficient code, paired tests written together, and updates to related repository documents.
5. **[`review`](skills/review/SKILL.md).** Review changes top-down in order: integration and end-to-end tests, module spec tests, unit tests, and implementation.

## Standalone skills

- **[`devenv`](skills/devenv/SKILL.md).** Create or update a reproducible development environment using a plain Nix flake (`flake.nix`, `flake.lock`) and `direnv` (`.envrc`). Included in `packs/basic`.

## Repository layout

- **`skills/`.** Contains first-party skills maintained directly in this repository.
- **[`packs/`](packs/README.md).** Contains skill packs built from relative symlinks to skills in `skills/` or `vendors/`.
- **[`vendors/`](vendors/README.md).** Stores selected directories from third-party skill repositories tracked in `vendors/manifest.json`.
- **[`justfile`](justfile).** Runs shallow sparse-checkout commands to add, list, update, and remove third-party skill repositories in `vendors/`.

## Artifacts layout

```text
.scratch/
  <feature-slug>/
    spec.md
    tasks/
      01-<task-slug>.md
      02-<task-slug>.md
```

## Three-tier testing model

- **Integration and end-to-end tests.** Cover the 80% core usage scenarios across real seams.
- **Module spec tests.** Cover common usage scenarios for each module through its public interface.
- **Unit tests.** Cover corner cases only on critical paths or critical entities such as functions, structs, and classes.

## Installation

First-party skills live under `skills/<name>/SKILL.md`, and `packs/` groups skills with relative symlinks. The five top-down workflow skills set `disable-model-invocation: true`, while standalone skills such as `devenv` can be invoked automatically by the agent or explicitly by name. GitHub Actions publishes dereferenced copies of `packs/` to the `dist` branch, so you can install any pack directly with `npx skills add`:

```bash
npx skills add https://github.com/RMTT/skills/tree/dist/packs/top-down --skill '*' -y
npx skills add https://github.com/RMTT/skills/tree/dist/packs/basic --skill '*' -y
```

Invoke each top-down workflow skill by name: `/lets-talk`, `/to-spec`, `/to-tasks`, `/implement`, or `/review`. Standalone skills such as `/devenv` can also be invoked explicitly or triggered automatically when relevant.
