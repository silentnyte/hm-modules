# shellcheck shell=bash
usage() {
  echo "Usage: $0 <search-path> [--dry-run]"
  echo "  Finds and optionally deletes broken symlinks pointing to /nix/store."
  exit 1
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
  usage
fi

SEARCH_PATH="$1"
DRY_RUN=false

if [[ "${2:-}" == "--dry-run" ]]; then
  DRY_RUN=true
elif [[ -n "${2:-}" ]]; then
  usage
fi

if [ "$DRY_RUN" = true ]; then
  ACTION="Would delete"
else
  ACTION="Deleting"
fi

echo "Searching for broken symlinks to /nix/store in: $SEARCH_PATH"
if [ "$DRY_RUN" = true ]; then
  echo "(Dry-run mode: no files will be deleted)"
fi

while IFS= read -r -d '' link_path; do
  target=$(readlink "$link_path")
  if [[ "$target" == /nix/store/* && ! -e "$target" ]]; then
    echo "$ACTION $link_path -> $target"
    if [ "$DRY_RUN" = false ]; then
      rm "$link_path"
    fi
  fi
done < <(fd -0 -t l -u '' "$SEARCH_PATH" --mount)
