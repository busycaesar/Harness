#!/usr/bin/env bash
# Writes a patch of the project's uncommitted changes, leaving out `.claude/` and the work items folder.
# Run from the project root: bash write-diff.sh <work-items path> <output file> [starting diff file]
# Without a starting diff: writes the starting diff (`git diff HEAD`, then each untracked file), only when there are changes.
# With one: writes the diff from the original code (HEAD plus the starting diff) to the files on disk,
# over every file the uncommitted changes or the starting diff touch.
# Paths in the patch are relative to the project root. Changes no git state.
set -euo pipefail

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  echo "usage: bash write-diff.sh <work-items path> <output file> [starting diff file]" >&2
  exit 2
fi

work_items="${1%/}"
out="$2"
start="${3:-}"
root="$PWD"
git rev-parse --is-inside-work-tree >/dev/null
case "$out" in /*) ;; *) out="$root/$out" ;; esac
if [ -n "$start" ]; then
  case "$start" in /*) ;; *) start="$root/$start" ;; esac
  [ -r "$start" ] || { echo "cannot read starting diff: $start" >&2; exit 2; }
fi

exclude=(-- . ':(exclude).claude' ":(exclude)$work_items")
apply_exclude=(--exclude='.claude/*' --exclude="$work_items/*")
diff_opts=(--binary --no-color --no-ext-diff --no-textconv --no-renames)

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
ceil="$(dirname -- "$tmp")"

# Exit status 1 from `git diff --no-index` means the files differ, not an error.
no_index() {
  local rc=0
  git diff --no-index "${diff_opts[@]}" "$@" || rc=$?
  [ "$rc" -le 1 ]
}

if [ -z "$start" ]; then
  {
    git diff HEAD "${diff_opts[@]}" --src-prefix=a/ --dst-prefix=b/ "${exclude[@]}"
    git ls-files -z --others --exclude-standard "${exclude[@]}" |
      while IFS= read -r -d '' f; do
        no_index --src-prefix=a/ --dst-prefix=b/ /dev/null "$f"
      done
  } >"$tmp/patch"
  if [ -s "$tmp/patch" ]; then
    cp "$tmp/patch" "$out"
    echo "wrote $out"
  else
    echo "no uncommitted changes: nothing written"
  fi
  exit 0
fi

# Every file the uncommitted changes or the starting diff touch.
{
  git diff HEAD -z --name-only --no-renames "${exclude[@]}"
  git ls-files -z --others --exclude-standard "${exclude[@]}"
  git apply -z --numstat "${apply_exclude[@]}" "$start" |
    while IFS= read -r -d '' rec; do
      rec="${rec#*$'\t'}"
      printf '%s\0' "${rec#*$'\t'}"
    done
} | sort -zu >"$tmp/files"

# The original code: each listed file as HEAD has it, with the starting diff applied.
mkdir -p "$tmp/a" "$tmp/b"
while IFS= read -r -d '' f; do
  mode="$(git ls-tree HEAD -- "$f" | cut -d' ' -f1)"
  [ -n "$mode" ] || continue
  mkdir -p "$tmp/a/$(dirname -- "$f")"
  case "$mode" in
    120000) ln -s "$(git cat-file blob "HEAD:$f")" "$tmp/a/$f" ;;
    100644 | 100755)
      git cat-file blob "HEAD:$f" >"$tmp/a/$f"
      if [ "$mode" = 100755 ]; then chmod +x "$tmp/a/$f"; fi
      ;;
  esac
done <"$tmp/files"
# Stop git from finding a repository above the temporary folder.
(cd "$tmp/a" && GIT_CEILING_DIRECTORIES="$ceil" git apply --binary "${apply_exclude[@]}" "$start")

# The changed code: each listed file as it is on disk.
while IFS= read -r -d '' f; do
  if [ -e "$f" ] || [ -L "$f" ]; then
    mkdir -p "$tmp/b/$(dirname -- "$f")"
    cp -P -p -- "$f" "$tmp/b/$f"
  fi
done <"$tmp/files"

: >"$tmp/patch"
while IFS= read -r -d '' f; do
  in_a=0 in_b=0
  if [ -e "$tmp/a/$f" ] || [ -L "$tmp/a/$f" ]; then in_a=1; fi
  if [ -e "$tmp/b/$f" ] || [ -L "$tmp/b/$f" ]; then in_b=1; fi
  if [ "$in_a" = 1 ] && [ "$in_b" = 1 ]; then
    (cd "$tmp" && GIT_CEILING_DIRECTORIES="$ceil" no_index --no-prefix "a/$f" "b/$f")
  elif [ "$in_b" = 1 ]; then
    (cd "$tmp/b" && GIT_CEILING_DIRECTORIES="$ceil" no_index --src-prefix=a/ --dst-prefix=b/ /dev/null "$f")
  elif [ "$in_a" = 1 ]; then
    (cd "$tmp/a" && GIT_CEILING_DIRECTORIES="$ceil" no_index --src-prefix=a/ --dst-prefix=b/ "$f" /dev/null)
  fi
done <"$tmp/files" >>"$tmp/patch"

cp "$tmp/patch" "$out"
echo "wrote $out"
