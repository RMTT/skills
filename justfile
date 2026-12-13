set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments

# Show available recipes.
default:
    @just --list

# Fail fast if tracked files have uncommitted changes.
_ensure-clean:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! git diff --quiet || ! git diff --cached --quiet; then
        echo "Error: working tree has uncommitted changes in tracked files. Commit or stash them first." >&2
        exit 1
    fi

# List tracked third-party skill repositories from vendors/manifest.json.
vendor-list:
    #!/usr/bin/env bash
    set -euo pipefail
    manifest="vendors/manifest.json"
    if ! command -v jq >/dev/null 2>&1; then
        echo "Error: jq is required to read $manifest." >&2
        exit 1
    fi
    if [[ ! -f "$manifest" ]]; then
        echo "Error: missing $manifest." >&2
        exit 1
    fi
    if ! jq -e 'type == "object"' "$manifest" >/dev/null; then
        echo "Error: $manifest must contain a JSON object." >&2
        exit 1
    fi
    if jq -e 'length == 0' "$manifest" >/dev/null; then
        echo "No vendors tracked in vendors/manifest.json."
        exit 0
    fi
    while IFS=$'\t' read -r name branch rev url paths_desc; do
        status="missing"
        [[ -d "vendors/$name" ]] && status="present"
        short_rev="${rev:0:7}"
        [[ -z "$short_rev" ]] && short_rev="none"
        printf "%s\t%s\t%s\t%s\t%s\t[%s]\n" "$name" "$branch" "$short_rev" "$url" "$paths_desc" "$status"
    done < <(jq -r 'to_entries | sort_by(.key)[] | [.key, .value.branch, (.value.rev // ""), .value.url, (if (.value.paths // []) | length > 0 then (.value.paths | join(",")) else "all" end)] | @tsv' "$manifest")

# Add a shallow, sparse-checked-out third-party skill repository and record it in vendors/manifest.json.
vendor-add name url branch="main" *paths: _ensure-clean
    #!/usr/bin/env bash
    set -euo pipefail
    name="$1"
    url="$2"
    branch="$3"
    shift 3
    manifest="vendors/manifest.json"
    if ! command -v jq >/dev/null 2>&1; then
        echo "Error: jq is required to update $manifest." >&2
        exit 1
    fi
    if [[ ! "$name" =~ ^[a-zA-Z0-9._-]+$ ]]; then
        echo "Error: invalid vendor name '$name'. Use only letters, digits, dots, underscores, or hyphens." >&2
        exit 1
    fi
    if [[ ! -f "$manifest" ]]; then
        echo "Error: missing $manifest." >&2
        exit 1
    fi
    if ! jq -e 'type == "object"' "$manifest" >/dev/null; then
        echo "Error: $manifest must contain a JSON object." >&2
        exit 1
    fi
    if jq -e --arg name "$name" 'has($name)' "$manifest" >/dev/null; then
        echo "Error: vendor '$name' is already tracked in $manifest." >&2
        exit 1
    fi
    if [[ -e "vendors/$name" ]]; then
        echo "Error: vendors/$name already exists on disk." >&2
        exit 1
    fi

    clean_paths=()
    for raw_path in "$@"; do
        p="$raw_path"
        while [[ "$p" == ./* ]]; do p="${p#./}"; done
        while [[ "$p" == */ ]]; do p="${p%/}"; done
        if [[ -z "$p" || "$p" == "." || "$p" == /* || "/$p/" == *"/../"* ]]; then
            echo "Error: invalid subpath '$raw_path'." >&2
            exit 1
        fi
        clean_paths+=("$p")
    done

    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT

    if [[ "${#clean_paths[@]}" -gt 0 ]]; then
        git clone --depth=1 --filter=blob:none --no-checkout --single-branch --branch "$branch" "$url" "$tmp/repo"
        git -C "$tmp/repo" sparse-checkout init --cone
        git -C "$tmp/repo" sparse-checkout set "${clean_paths[@]}"
        git -C "$tmp/repo" checkout
        rev="$(git -C "$tmp/repo" rev-parse HEAD)"
        mkdir -p "$tmp/out"
        for p in "${clean_paths[@]}"; do
            if [[ ! -e "$tmp/repo/$p" ]]; then
                echo "Error: path '$p' not found in $url ($branch)." >&2
                exit 1
            fi
            mkdir -p "$tmp/out/$(dirname "$p")"
            cp -PR "$tmp/repo/$p" "$tmp/out/$p"
        done
        paths_json="$(printf '%s\n' "${clean_paths[@]}" | jq -R . | jq -s .)"
    else
        git clone --depth=1 --single-branch --branch "$branch" "$url" "$tmp/repo"
        rev="$(git -C "$tmp/repo" rev-parse HEAD)"
        rm -rf "$tmp/repo/.git"
        mv "$tmp/repo" "$tmp/out"
        paths_json="[]"
    fi

    mv "$tmp/out" "vendors/$name"
    jq -S --arg name "$name" --arg url "$url" --arg branch "$branch" --arg rev "$rev" --argjson paths "$paths_json" \
        '.[$name] = {branch: $branch, paths: $paths, rev: $rev, url: $url}' "$manifest" > "$tmp/manifest.json"
    mv "$tmp/manifest.json" "$manifest"

    git add -A "vendors/$name" "$manifest"
    git commit -m "Add vendor $name (${rev:0:7})"

# Update one vendor or all tracked vendors using shallow sparse checkout.
vendor-update name="": _ensure-clean
    #!/usr/bin/env bash
    set -euo pipefail
    target="${1:-}"
    manifest="vendors/manifest.json"
    if ! command -v jq >/dev/null 2>&1; then
        echo "Error: jq is required to read $manifest." >&2
        exit 1
    fi
    if [[ ! -f "$manifest" ]]; then
        echo "Error: missing $manifest." >&2
        exit 1
    fi
    if ! jq -e 'type == "object"' "$manifest" >/dev/null; then
        echo "Error: $manifest must contain a JSON object." >&2
        exit 1
    fi

    tmp=""
    cleanup() {
        if [[ -n "${tmp:-}" ]]; then
            rm -rf "$tmp"
        fi
    }
    trap cleanup EXIT

    update_one() {
        local vname="$1"
        local url branch current_rev
        url="$(jq -r --arg name "$vname" '.[$name].url' "$manifest")"
        branch="$(jq -r --arg name "$vname" '.[$name].branch' "$manifest")"
        current_rev="$(jq -r --arg name "$vname" '.[$name].rev // ""' "$manifest")"

        local paths=()
        while IFS= read -r p; do
            [[ -n "$p" ]] && paths+=("$p")
        done < <(jq -r --arg name "$vname" '.[$name].paths // [] | .[]' "$manifest")

        local remote_rev
        remote_rev="$(git ls-remote "$url" "refs/heads/$branch" | awk 'NR==1 {print $1}')"
        if [[ -z "$remote_rev" ]]; then
            echo "Error: could not resolve branch '$branch' from $url." >&2
            exit 1
        fi
        if [[ -n "$current_rev" && "$remote_rev" == "$current_rev" && -d "vendors/$vname" ]]; then
            echo "$vname is already up to date (${current_rev:0:7})."
            return 0
        fi

        tmp="$(mktemp -d)"
        if [[ "${#paths[@]}" -gt 0 ]]; then
            git clone --depth=1 --filter=blob:none --no-checkout --single-branch --branch "$branch" "$url" "$tmp/repo"
            git -C "$tmp/repo" sparse-checkout init --cone
            git -C "$tmp/repo" sparse-checkout set "${paths[@]}"
            git -C "$tmp/repo" checkout
            local new_rev
            new_rev="$(git -C "$tmp/repo" rev-parse HEAD)"
            mkdir -p "$tmp/out"
            for p in "${paths[@]}"; do
                if [[ ! -e "$tmp/repo/$p" ]]; then
                    echo "Error: path '$p' not found in $url ($branch)." >&2
                    exit 1
                fi
                mkdir -p "$tmp/out/$(dirname "$p")"
                cp -PR "$tmp/repo/$p" "$tmp/out/$p"
            done
        else
            git clone --depth=1 --single-branch --branch "$branch" "$url" "$tmp/repo"
            local new_rev
            new_rev="$(git -C "$tmp/repo" rev-parse HEAD)"
            rm -rf "$tmp/repo/.git"
            mv "$tmp/repo" "$tmp/out"
        fi

        rm -rf "vendors/$vname"
        mv "$tmp/out" "vendors/$vname"
        jq -S --arg name "$vname" --arg rev "$new_rev" '.[$name].rev = $rev' "$manifest" > "$tmp/manifest.json"
        mv "$tmp/manifest.json" "$manifest"
        rm -rf "$tmp"
        tmp=""

        git add -A "vendors/$vname" "$manifest"
        git commit -m "Update vendor $vname to ${new_rev:0:7}"

        if [[ -d "packs" ]]; then
            local broken
            broken="$(find packs -type l ! -exec test -e {} \; -print || true)"
            if [[ -n "$broken" ]]; then
                echo "Warning: broken symlinks found in packs/:" >&2
                echo "$broken" >&2
            fi
        fi
    }

    if [[ -n "$target" ]]; then
        if ! jq -e --arg name "$target" 'has($name)' "$manifest" >/dev/null; then
            echo "Error: vendor '$target' not found in $manifest." >&2
            exit 1
        fi
        update_one "$target"
        exit 0
    fi

    if jq -e 'length == 0' "$manifest" >/dev/null; then
        echo "No vendors tracked in vendors/manifest.json."
        exit 0
    fi

    names=()
    while IFS= read -r vname; do
        [[ -n "$vname" ]] && names+=("$vname")
    done < <(jq -r 'keys | sort[]' "$manifest")
    for vname in "${names[@]}"; do
        update_one "$vname"
    done

# Remove a tracked vendor directory and its entry in vendors/manifest.json.
vendor-remove name: _ensure-clean
    #!/usr/bin/env bash
    set -euo pipefail
    target="$1"
    manifest="vendors/manifest.json"
    if ! command -v jq >/dev/null 2>&1; then
        echo "Error: jq is required to update $manifest." >&2
        exit 1
    fi
    if [[ ! -f "$manifest" ]]; then
        echo "Error: missing $manifest." >&2
        exit 1
    fi
    if ! jq -e 'type == "object"' "$manifest" >/dev/null; then
        echo "Error: $manifest must contain a JSON object." >&2
        exit 1
    fi
    if ! jq -e --arg name "$target" 'has($name)' "$manifest" >/dev/null; then
        echo "Error: vendor '$target' not found in $manifest." >&2
        exit 1
    fi
    if git ls-files --error-unmatch "vendors/$target" >/dev/null 2>&1; then
        git rm -r "vendors/$target"
    elif [[ -e "vendors/$target" ]]; then
        rm -rf "vendors/$target"
    fi
    tmp_manifest="$(mktemp)"
    jq -S --arg name "$target" 'del(.[$name])' "$manifest" > "$tmp_manifest"
    mv "$tmp_manifest" "$manifest"
    git add "$manifest"
    git commit -m "Remove vendor $target"
    if [[ -d "packs" ]]; then
        broken="$(find packs -type l ! -exec test -e {} \; -print || true)"
        if [[ -n "$broken" ]]; then
            echo "Warning: broken symlinks found in packs/:" >&2
            echo "$broken" >&2
        fi
    fi
