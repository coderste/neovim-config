#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
destination="${XDG_CONFIG_HOME:-$HOME/.config}/${NVIM_APPNAME:-nvim}"

mkdir -p -- "$destination"
destination=$(cd -- "$destination" && pwd -P)
if [[ "$destination" == "$repo_dir" ]]; then
    printf 'This checkout is already the active Neovim config at %s.\n' "$destination"
    exit 0
fi

backup_dir=$(mktemp -d "${destination}.backup.XXXXXX")
if git -C "$repo_dir" ls-files -z -- init.lua lazy-lock.json lua/ |
    rsync --recursive --checksum --from0 --files-from=- --backup --backup-dir="$backup_dir" \
        -- "$repo_dir/" "$destination/"; then
    printf 'Neovim config synced to %s.\n' "$destination"
else
    printf 'Neovim config sync failed. Any backups are in %s.\n' "$backup_dir" >&2
    exit 1
fi

if ! rmdir -- "$backup_dir" 2>/dev/null; then
    printf 'Replaced files were backed up in %s.\n' "$backup_dir"
fi
