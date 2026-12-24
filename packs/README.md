# Skill packs

Each subdirectory under `packs/` is a skill pack built from relative symlinks to skill directories in `skills/` or `vendors/`.

## Available packs

- `packs/top-down/` links five skills from `skills/`: `lets-talk`, `to-spec`, `to-tasks`, `implement`, and `review`.
- `packs/basic/` links four skills: `devenv` from `skills/`, and `unslop`, `deep-research`, and `research-visuals` from `vendors/`.

## Installing a pack

The workflow in [`.github/workflows/publish-dist.yml`](../.github/workflows/publish-dist.yml) publishes dereferenced copies of `packs/` to the `dist` branch on every push to `main`. Install a pack directly from `dist` with `npx skills add`:

```bash
npx skills add https://github.com/RMTT/skills/tree/dist/packs/top-down --skill '*' -y
npx skills add https://github.com/RMTT/skills/tree/dist/packs/basic --skill '*' -y
```

## Adding skills to a pack

Run these commands from the repository root.

Link a skill from `skills/`:

```bash
mkdir -p packs/<pack-name>
ln -s ../../skills/<skill-name> packs/<pack-name>/<skill-name>
```

Link a skill from `vendors/`:

```bash
ln -s ../../vendors/<vendor-name>/skills/<skill-name> packs/<pack-name>/<skill-name>
```
