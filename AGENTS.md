# AGENTS.md

Rules and boundaries for maintaining this NixOS flake. See `README.md` for user commands and the directory overview.

## Where Things Belong

| Location | Put here | Keep out |
| --- | --- | --- |
| `modules/common/` | Headless-safe defaults for all machines (Nix, firewall, CLI tools, AppArmor, minimal `nixvim`) | GUI, unfree packages, heavy runtimes |
| `modules/server/` | Server-only config on top of `common` (SSH, fail2ban, nftables) | `modules/personal/`, `fleet.*`, `extraPackages` |
| `modules/personal/` | Reusable workstation baseline and opt-in host modules (`gaming`, `laptop`, `secureBoot`, `btrfsLuks`) | Owner identity/mirrors, single-machine hardware quirks |
| `hosts/noctiro.nix` | Owner defaults (username, UID/GID, timezone, locale, Nix mirrors) | Machine-specific hardware or secrets |
| `hosts/<name>/default.nix` | Tracked per-host config (explicit role import, hardware, GPU, tuning) | Disk IDs, local secrets, generated hardware config |
| `hosts/<name>/site.nix` (+ `hardware-configuration.nix`, `provider.nix`, `admin.pub`) | Gitignored machine-local config loaded via `--impure` | Anything committed to Git |
| `packages/` | `nixos-unstable-small` picks (`extraPackages`), custom derivations, `uv-tools/` | NixOS module configuration |

## Design Rules

- **Keep the tree flat (2–3 levels).** Do not add single-file directories, thin wrapper layers (`roles/`, `system/`, `custom/`, `owners/`), or one-file-per-app splits. Group small related configs (`apps.nix`, `dev.nix`, `fleet.nix`).
- **Keep `common` minimal and headless-safe.** In `modules/common/editor.nix`, keep `nixpkgs.useGlobalPackages = true` and `withNodeJs/withPerl/withPython3/withRuby = lib.mkDefault false`.
- **Keep `modules/default.nix` exports flat and small.** Flake `nixosModules` must be a flat attrset. Export only the 3 baselines (`common`, `server`, `personal`) and opt-in host modules—never internal sub-modules.
- **Require explicit host roles.** Every host imports `nixosModules.personal` or `nixosModules.server` in `hosts/<name>/default.nix` or `site.nix`. Never add implicit role fallbacks or directory-based guessing in `hosts/default.nix`.
- **Use `lib.mkDefault` in shared modules** so hosts can override values without `lib.mkForce`.
- **Use `fleet.apps.<name>` for desktop apps** with GNOME favorites, shortcuts, or default file associations so `enable = false` removes both the package and its desktop integration.
- **Reuse `fleet.fonts.primary`** instead of hardcoding font family names across desktop apps and GNOME settings.
- **Keep `extraPackages` scoped and null-safe.** Add targeted `allowUnfreePackages` in `packages/default.nix` rather than enabling unfree globally on `desktop-nixpkgs`. Only `nixosModules.personal` receives `extraPackages`; consumers must accept `extraPackages ? { }` and ignore `null` entries (e.g., on `aarch64-linux`).

## Do Not Break

- **Gitignored host files & `--impure`:** `hosts/default.nix` discovers `site.nix` from `/etc/nixos/hosts` and `./.`. Preserve gitignored local files when moving host directories, and never break `--impure` loading.
- **No secrets in Git or the Nix store:** Credentials, SSH private keys, signing keys (`/var/lib/sbctl`), and Mihomo subscription URLs stay runtime-only.
- **Do not rename `/etc/nixos-personal`:** `modules/personal/fleet.nix` symlinks `fleet.userFiles` from `/etc/nixos-personal/<name>` via `systemd.user.tmpfiles` (`L` rules). Renaming it breaks existing home symlinks.
- **Keep NBook install files in sync:** `fleet.storage.btrfsLuks.mapperName` in `hosts/NBook/default.nix` must match `hosts/NBook/disko.nix`, and `hosts/NBook/install.sh` must stay working after any path change.
- **Keep `checks/default.nix` fast and eval-only:** Only force `system.build.toplevel.drvPath` (`nbook-eval`, `server-eval`). Do not add brittle option assertions or heavy VM tests unless asked.

## Workflow & Safety

- **Track new files before checking:** Nix ignores untracked files in Git flakes. Run `git add -N <path>` on any new `.nix` file before `just check` or builds.
- **Verify changes with `just check`** (`nix flake check --impure /etc/nixos`).
- **Verify pure refactors via `drvPath`:** Compare `nix eval --impure --raw /etc/nixos#nixosConfigurations.NBook.config.system.build.toplevel.drvPath` before and after when the system closure should not change.
- **Never activate or commit unprompted:** Do not run `just switch`, `just boot`, `just test`, `nixos-rebuild switch`, `git commit`, or `git push` unless explicitly asked.

## Documentation

- Write `README.md`, `docs/*.md`, and comments in plain, concise English.
- Document rules, usage, and non-obvious rationale—not file inventories or change logs.
- Update links in `docs/*.md` whenever headings or file paths change.
