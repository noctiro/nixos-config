#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
action="${1:?missing rebuild action}"
shift

cmd=(nixos-rebuild "$action")
case "$action" in
    test|boot|switch) cmd+=(--sudo) ;;
esac

if (($# > 0)) && [[ -n "$1" && "$1" != -* ]]; then
    cmd+=(--impure --flake "${repo_root}#$1")
    shift
else
    cmd+=(--impure --flake "$repo_root")
    if (($# > 0)) && [[ -z "$1" ]]; then
        shift
    fi
fi
cmd+=("$@")

printf '%s' "${cmd[0]}"
printf ' %q' "${cmd[@]:1}"
printf '\n'
exec "${cmd[@]}"
