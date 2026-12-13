# Vendor skills

Store selected directories from third-party skill repositories under `vendors/<vendor-name>/`. Track each source in [`vendors/manifest.json`](manifest.json) and manage updates from the repository root with [`justfile`](../justfile).

## Manifest format

`vendors/manifest.json` stores a JSON object keyed by vendor name:

```json
{
  "<name>": {
    "branch": "<branch>",
    "paths": ["<subpath>"],
    "rev": "<commit-sha>",
    "url": "<repository-url>"
  }
}
```

When `paths` is non-empty, `just` performs a shallow sparse checkout and copies only those subdirectories into `vendors/<name>/`. When `paths` is empty, `just` copies the entire repository tree at depth one without `.git` history.

## Managing vendors with just

Run these recipes from the repository root:

```bash
just vendor-list
just vendor-add <name> <repository-url> [branch] [paths...]
just vendor-update [name]
just vendor-remove <name>
```

- `vendor-list` prints every tracked entry in `vendors/manifest.json` and reports whether `vendors/<name>/` exists on disk.
- `vendor-add` shallow-clones the upstream repository, copies the selected `paths`, records the `rev` commit SHA in `vendors/manifest.json`, and commits `vendors/<name>/` and the manifest. The default branch is `main`.
- `vendor-update` checks upstream `rev` via `git ls-remote`, skips unchanged vendors, replaces `vendors/<name>/` with the latest shallow checkout when upstream advances, updates `rev` in `vendors/manifest.json`, and commits the change.
- `vendor-remove` deletes `vendors/<name>/`, removes the entry from `vendors/manifest.json`, commits the removal, and warns about any broken symlinks under `packs/`.

## Linking vendor skills into packs

To include a skill from `vendors/<vendor-name>/` in a pack, add a relative symlink under `packs/<pack-name>/`. See [`packs/README.md`](../packs/README.md) for the `ln -s` command.
