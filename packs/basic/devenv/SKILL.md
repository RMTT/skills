---
name: devenv
description: Create or update a reproducible development environment using a plain Nix flake (flake.nix, flake.lock) and direnv (.envrc). Use when setting up a project dev shell, adding tools or toolchains to a Nix flake, or configuring direnv with use flake.
---

# Devenv

Create or update a reproducible development environment for a repository using a plain `nixpkgs` Nix flake (`flake.nix`, `flake.lock`) and `direnv` (`.envrc`).

## Process

### 1. Inspect the repository

Before writing or editing Nix files, gather verified facts from the repository:

- **Existing Nix and direnv files.** Check for `flake.nix`, `flake.lock`, `.envrc`, `.gitignore`, `shell.nix`, and `default.nix`. If `flake.nix` already exists, preserve its existing inputs, non-`devShells` outputs, overlays, and custom settings; update only what is needed unless the user asks for a rewrite. If `shell.nix` or `default.nix` exists, inspect what it provides and confirm before removing legacy files.
- **Project toolchain and dependencies.** Detect required tools from repository files rather than guessing: language manifests and version files (`package.json`, `.nvmrc`, `.node-version`, `Cargo.toml`, `rust-toolchain.toml`, `go.mod`, `pyproject.toml`, `.python-version`, `Gemfile`, `mix.exs`), build/task files (`justfile`, `Makefile`, `CMakeLists.txt`), CI workflows (`.github/workflows/*`), and scripts.
- **Local tooling.** Check whether `nix` and `direnv` are installed and whether the workspace is a Git repository.

### 2. Select inputs, packages, and shell configuration

Keep the flake minimal, cross-platform, and scoped strictly to the project:

- **Single `nixpkgs` input by default.** Pin `nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";` unless the project already pins another channel or the user asks for a stable branch. Do not introduce `flake-utils`, `flake-parts`, or `devenv.sh` unless the repository already uses them or the user explicitly asks for them. Add extra inputs (such as `rust-overlay`) only when `nixpkgs` cannot satisfy an explicit toolchain requirement.
- **Four standard systems.** Support `x86_64-linux`, `aarch64-linux`, `x86_64-darwin`, and `aarch64-darwin` via `nixpkgs.lib.genAttrs`. Guard OS-specific packages with `nixpkgs.lib.optionals pkgs.stdenv.isLinux [ ... ]` or `pkgs.stdenv.isDarwin` so evaluation succeeds on both Linux and macOS.
- **Project-specific packages only.** Include compilers, runtimes, package managers, task runners, formatters, linters, and native build tools (`pkg-config`, headers, libraries) required by the project. Match pinned versions declared in the repository (for example `pkgs.nodejs_22`, `pkgs.python312`) when relevant. Omit personal editor or shell tools (such as `neovim`, `tmux`, `fzf`, or `starship`) unless repository scripts depend on them.
- **Verify attribute names.** When unsure of a `nixpkgs` attribute name, verify it with `nix eval nixpkgs#<attr>.meta.description` or `nix search nixpkgs <query>` instead of guessing.
- **Clean shell configuration.** Use `pkgs.mkShell` with explicit `pkgs.<name>` entries in `packages`. Use `env = { ... };` for static environment variables instead of `export` lines in `shellHook`. Keep `shellHook` empty or minimal, fast, idempotent, and free of network calls or side effects. Avoid `allowUnfree = true` unless a required package actually has an unfree license; only then switch from `nixpkgs.legacyPackages.${system}` to `import nixpkgs { inherit system; config.allowUnfree = true; }`.

### 3. Write or update `flake.nix`

For a new flake, use this baseline structure:

```nix
{
  description = "Development shell for <project>";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            # Add project tools, e.g.:
            # pkgs.just
            # pkgs.jq
          ];
        };
      });
    };
}
```

Use 2-space indentation (or format with `nixfmt` if available). Keep `devShells.<system>.default` for everyday development, and add named shells only when distinct workflows need separate toolsets.

### 4. Configure `direnv` and Git tracking

- **Write `.envrc`.** Create `.envrc` containing `use flake`. If `.envrc` already exists, preserve unrelated directives and ensure `use flake` is present.
- **Ignore `.direnv/`.** Ensure `.direnv/` is listed in the repository's `.gitignore` (create `.gitignore` or append `.direnv/` if missing) so contributors without a global ignore rule do not commit direnv cache files.
- **Keep flake files tracked.** Track `flake.nix`, `flake.lock`, and `.envrc` in Git (never add them to `.gitignore` unless the user explicitly asks to keep `.envrc` local).
- **Make new flake files visible to Nix.** In a Git repository, Nix flakes ignore untracked files. Before running `nix` commands, run `git add -N flake.nix` (and `git add -N` on any other newly created local file referenced by `flake.nix`) so Nix can read them without prematurely staging edits.

### 5. Lock and verify the environment

- **Generate or preserve `flake.lock`.** Run `nix flake lock` for a new flake or when inputs change. Do not run `nix flake update` on an existing `flake.lock` unless the user asks to upgrade inputs. If `flake.lock` is newly created in a Git repository, run `git add -N flake.lock`.
- **Validate the flake.** Run `nix flake check` (or `nix flake check --no-build` if unrelated heavy checks exist) to verify the flake evaluates cleanly.
- **Verify tools inside the dev shell.** Run `nix develop --command ...` to confirm the shell builds and exposes the expected binaries and versions (for example `nix develop --command sh -c 'just --version && jq --version'`).
- **Activate `direnv`.** If `direnv` is installed in the local workspace, run `direnv allow` to authorize `.envrc`.
- **When `nix` is unavailable.** If `nix` is not installed or network access is unavailable, do not claim the environment was verified. Report what could not run and give the user the exact local commands to finish setup (`git add -N flake.nix`, `nix flake lock`, `nix flake check`, `nix develop`, `direnv allow`).

### 6. Completion criterion

Confirm that `flake.nix`, `flake.lock` (when `nix` is available), `.envrc`, and `.gitignore` (ignoring `.direnv/`) are in place, and that `nix flake check` and `nix develop --command ...` pass for the configured tools (or explicitly state why Nix verification could not run). Report a concise summary of the files created or updated, the packages and environment settings configured, and any remaining user step (such as running `direnv allow` or committing `flake.nix`, `flake.lock`, and `.envrc`).
