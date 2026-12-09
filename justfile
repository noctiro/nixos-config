flake := justfile_directory()

[private]
default:
    @{{ just_executable() }} --list --unsorted

[private]
_rebuild action sudo_flag="" host="" args="":
    nixos-rebuild {{ action }}{{ if sudo_flag != "" { " " + sudo_flag } else { "" } }} --impure --flake "{{ flake }}{{ if host == "" { "" } else if host =~ '^-' { "" } else { "#" + host } }}"{{ if host =~ '^-' { " " + host } else { "" } }}{{ if args != "" { " " + args } else { "" } }}

# Check flake evaluation and config
check *args:
    nix flake check --impure "{{ flake }}"{{ if args != "" { " " + args } else { "" } }}

# Build without activating (default: current host)
build host="" *args: (_rebuild "build" "" host args)

# Activate temporarily until reboot (default: current host)
test host="" *args: (_rebuild "test" "--sudo" host args)

# Build and set for next boot (default: current host)
boot host="" *args: (_rebuild "boot" "--sudo" host args)

# Build and switch immediately (default: current host)
switch host="" *args: (_rebuild "switch" "--sudo" host args)

# Update flake.lock (all inputs if omitted)
update *inputs:
    nix flake update --flake "{{ flake }}"{{ if inputs != "" { " " + inputs } else { "" } }}
