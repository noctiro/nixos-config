# nixos-config

Personal NixOS 26.11 configuration for workstations and servers (selected desktop packages track `nixos-unstable-small`).

## Directory Structure

- `modules/`: Split by role; desktop and server configs stay independent
  - `common/`: Base config for all machines (Nix settings, firewall, CLI tools, AppArmor)
  - `server/`: Server config (adds SSH, fail2ban, nftables on top of `common/`)
  - `personal/`: Desktop config plus opt-in modules (gaming, laptop, Secure Boot, Btrfs+LUKS)
- `hosts/`: Per-host directories (`hosts/<hostname>/`) and user config (`hosts/noctiro.nix`)
- `packages/`: Third-party package sources (`nixos-unstable-small`, etc.) and custom packages
- `lib/`: Helper functions (disk layouts, dev toolchains)
- `devshells/`: Development shells (JDK versions, OpenWrt build environment)
- `checks/`: Fast flake checks for NBook and server evaluation
- `scripts/`: Repository maintenance scripts

## Conventions

1. **Adding a host**: Add `hosts/<hostname>/site.nix` to register a host automatically (`default.nix` in the same directory is also loaded if present). The directory name is the default hostname.
2. **Explicit roles**: Each host imports `nixosModules.personal` or `nixosModules.server` explicitly in `default.nix` or `site.nix`—no directory-based guessing or implicit defaults.
3. **Host-local state out of Git**: Machine-specific settings (hardware config, disk IDs, cloud provider options, SSH public keys) stay in Git-ignored `hosts/<hostname>/site.nix` and `hardware-configuration.nix`, read with `--impure` at build time. Secrets and subscription URLs are read only at runtime.
4. **App toggles**: Desktop apps are controlled via `fleet.apps.<name>`. Setting `enable = false` removes the app, its shortcuts, pinned favorites, and default file associations.
5. **Module exports**: [modules/default.nix](modules/default.nix) exports three base profiles (`common`, `server`, `personal`) and four optional modules (`gaming`, `laptop`, `secureBoot`, `btrfsLuks`), composed per host.

## Common Commands

A [`justfile`](justfile) is provided at the repo root (`just` is installed by `common`):

```bash
# List all tasks
just

# Check configuration
just check

# Build / test / next boot / switch now (defaults to current host, or pass a hostname)
just build
just test
just boot
just switch

# Check tag-pinned inputs for newer tags without editing flake.nix
just update-tags --check

# Update tag-pinned inputs (same major for SemVer; add --major to cross majors) and flake.lock
just update
just update nixpkgs
```

Without `just`:

```bash
nix flake check --impure /etc/nixos
nixos-rebuild switch --sudo --impure --flake /etc/nixos
```

Documentation: [Desktop Usage](docs/desktop.md) · [NBook Installation](docs/nbook.md) · [VPS Onboarding](docs/vps.md)

## License

Original configuration and documentation are licensed under [`AGPL-3.0-or-later`](LICENSE).
