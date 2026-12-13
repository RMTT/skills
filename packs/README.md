# Skill packs

Each subdirectory under `packs/` is a skill pack built from relative symlinks to skill directories in `skills/` or `vendors/`.

## Available packs

- `packs/top-down/` links five skills from `skills/`: `lets-talk`, `to-spec`, `to-tasks`, `implement`, and `review`.
- `packs/basic/` links three skills from `vendors/`: `unslop`, `archify`, and `archify-pr`.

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
