set positional-arguments
set shell := ["bash", "-euo", "pipefail", "-c"]
set script-interpreter := ["bash", "-euo", "pipefail"]

flake := justfile_directory()
rebuild := flake / "scripts/rebuild.sh"
update_tags := flake / "scripts/update-tags.sh"

[private]
default:
    @{{ just_executable() }} --justfile "{{ justfile() }}" --list --unsorted

# Check flake evaluation and config
[group('flake')]
[script]
check *args:
    cmd=(nix flake check --impure "{{ flake }}" "$@")
    printf '%s' "${cmd[0]}"; printf ' %q' "${cmd[@]:1}"; printf '\n'
    exec "${cmd[@]}"

# Update tag-pinned inputs in flake.nix
[group('flake')]
[arg('check', long, short='n', value='--check', help='Check for newer tags without editing flake.nix')]
[arg('major', long, value='--major', help='Allow SemVer major version bumps')]
update-tags check="" major="" *inputs:
    @"{{ update_tags }}" ${1:+"$1"} ${2:+"$2"} "${@:3}"

# Update tag-pinned inputs and flake.lock (all inputs if omitted)
[group('flake')]
[arg('major', long, value='--major', help='Allow SemVer major version bumps')]
[script]
update major="" *inputs:
    tag_args=(${1:+"$1"})
    for arg in "${@:2}"; do
        [[ "$arg" == -* ]] && break
        tag_args+=("$arg")
    done
    "{{ update_tags }}" "${tag_args[@]}"
    cmd=(nix flake update --flake "{{ flake }}" "${@:2}")
    printf '%s' "${cmd[0]}"; printf ' %q' "${cmd[@]:1}"; printf '\n'
    exec "${cmd[@]}"

# Build without activating (default: current host)
[group('system')]
build host="" *args:
    @"{{ rebuild }}" build "$@"

# Activate temporarily until reboot (default: current host)
[group('system')]
test host="" *args:
    @"{{ rebuild }}" test "$@"

# Build and set for next boot (default: current host)
[group('system')]
boot host="" *args:
    @"{{ rebuild }}" boot "$@"

# Build and switch immediately (default: current host)
[group('system')]
switch host="" *args:
    @"{{ rebuild }}" switch "$@"
