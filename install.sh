#!/usr/bin/env bash

# Installs the Harness into the current project's .claude/ folder, and its
# project-root files (such as .mcp.json) into the project root.
# Run it from the root of the project that should get the harness.

# Stop on errors, on unset variables, and on failures inside pipelines.
set -euo pipefail

# Where to fetch the harness from. Overridable for testing a fork or branch.
default_repo=https://github.com/busycaesar/Harness.git
repo=${HARNESS_REPO:-$default_repo}
ref=${HARNESS_REF:-Master}

# Folders the project owns: files here are installed once and never overwritten,
# so local edits survive updates.
project_owned=(config rules/project)

# Files installed into the project root instead of .claude/, once and never overwritten:
# the project owns them, so they stay out of the manifest.
project_root=(.mcp.json)

project=$(pwd)
target="$project/.claude"
# Lists the files the harness installed, one path per line relative to .claude/,
# so an update can delete those a newer version no longer ships.
manifest="$target/.harness-manifest"

die() {
  echo "harness: $*" >&2
  exit 1
}

# Succeeds when the path is a project-owned folder or lies inside one.
is_project_owned() {
  local dir
  for dir in "${project_owned[@]}"; do
    [[ "$1" == "$dir" || "$1" == "$dir/"* ]] && return 0
  done
  return 1
}

# Succeeds when the path is a file installed into the project root.
is_project_root() {
  local file
  for file in "${project_root[@]}"; do
    [[ "$1" == "$file" ]] && return 0
  done
  return 1
}

# Reduces a git URL to host/owner/name in lower case, so its https and ssh forms compare equal.
normalize_url() {
  local url=$1
  url=${url%/}
  url=${url%.git}
  url=${url#*://}
  url=${url#*@}
  url=${url/:/\/}
  printf '%s\n' "$url" | tr '[:upper:]' '[:lower:]'
}

# Succeeds when the project is the harness's own repository.
is_harness_repo() {
  # The harness's own layout: its installer and skip list beside its skill and command folders.
  [[ -f "$project/install.sh" && -f "$project/.distignore" && -d "$project/skills" && -d "$project/commands" ]] && return 0

  # A git remote that points at the harness repository.
  local remote
  while IFS= read -r remote; do
    remote=$(normalize_url "$remote")
    [[ "$remote" == "$(normalize_url "$default_repo")" || "$remote" == "$(normalize_url "$repo")" ]] && return 0
  done < <(git -C "$project" remote -v 2>/dev/null | awk '{print $2}' | sort -u)
  return 1
}

command -v git >/dev/null 2>&1 || die "git is required but not installed."

# Inside a git repo, refuse to run anywhere but its root.
if top=$(git -C "$project" rev-parse --show-toplevel 2>/dev/null); then
  [[ "$top" == "$project" ]] || die "run this from the project root: $top"
fi

is_harness_repo && die "this is the Harness repository itself; run the installer from the root of a project that should get the harness."

# Temporary workspace for the download, removed on exit.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Fetch the file list only: latest commit, no file contents yet.
git clone -q --depth 1 --filter=blob:none --no-checkout -b "$ref" "$repo" "$tmp/repo" || die "could not download the harness from $repo ($ref)."
cd "$tmp/repo"

# Build the skip list from .distignore. .distignore itself is always skipped.
ignore=(.distignore)
if git cat-file -e HEAD:.distignore 2>/dev/null; then
  while IFS= read -r line || [[ -n "$line" ]]; do
    # Strip comments, then surrounding whitespace.
    line=${line%%#*}
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    [[ -n "$line" ]] && ignore+=("$line")
  done < <(git show HEAD:.distignore)
fi

# Keep every file that no ignore entry matches, as a path, a folder or a file-name pattern.
files=()
while IFS= read -r path; do
  for pattern in "${ignore[@]}"; do
    [[ "$path" == "$pattern" || "$path" == "$pattern/"* || "${path##*/}" == $pattern ]] && continue 2
  done
  files+=("$path")
done < <(git ls-tree -r --name-only HEAD)

(( ${#files[@]} > 0 )) || die "nothing to install."

# Download the kept files only.
git checkout -q HEAD -- "${files[@]}"

installed=0
kept=0
# The new manifest: every shipped file but the project-root files and those in project-owned folders.
shipped="$tmp/shipped"
: > "$shipped"
for path in "${files[@]}"; do
  dest="$target/$path"
  if is_project_root "$path"; then
    dest="$project/$path"
  fi

  # Never overwrite an existing project-root file or file in a project-owned folder.
  if is_project_root "$path" || is_project_owned "$path"; then
    if [[ -e "$dest" ]]; then
      kept=$((kept + 1))
      continue
    fi
  else
    printf '%s\n' "$path" >> "$shipped"
  fi

  mkdir -p "$(dirname "$dest")"
  cp "$path" "$dest"
  installed=$((installed + 1))
done

# Delete the files the old manifest lists that this version no longer ships.
# Without an old manifest (a first install), delete nothing.
removed=0
if [[ -f "$manifest" ]]; then
  while IFS= read -r path; do
    # Only plain relative paths inside .claude/, and never in a project-owned folder.
    [[ -n "$path" && "$path" != /* && "/$path/" != */../* ]] || continue
    is_project_owned "$path" && continue
    dest="$target/$path"
    [[ -f "$dest" || -L "$dest" ]] || continue
    rm -f "$dest"
    removed=$((removed + 1))

    # Remove the folders this left empty, up to .claude/ itself; rmdir never removes a folder with files.
    dir=$(dirname "$path")
    while [[ "$dir" != "." ]] && ! is_project_owned "$dir" && rmdir "$target/$dir" 2>/dev/null; do
      dir=$(dirname "$dir")
    done
  done < <(LC_ALL=C comm -23 <(LC_ALL=C sort -u "$manifest") <(LC_ALL=C sort -u "$shipped"))
fi

mkdir -p "$target"
cp "$shipped" "$manifest"

echo "harness: installed $installed file(s) into $target and the project root"
(( kept == 0 )) || echo "harness: kept $kept existing project file(s) unchanged"
echo "harness: removed $removed file(s) no longer shipped"
