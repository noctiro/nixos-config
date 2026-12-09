# Onboarding a VPS

Requires an accessible NixOS VPS and access to your cloud provider's console. [Server Baseline](../modules/server/default.nix)

## Setup

Upload the admin SSH public key from your workstation (replace path and login address):

```bash
scp /path/to/admin.pub USER@VPS:admin.pub
```

Run on the VPS. The existing config moves to `/etc/nixos.before-fleet`. `server_name` defaults to the short hostname; override line 1 if needed:

```bash
server_name=$(hostname -s)
server_dir="/etc/nixos/hosts/$server_name"
sudo nix --extra-experimental-features 'nix-command flakes' \
  shell 'github:NixOS/nixpkgs/nixos-26.11#git' --command \
  git clone https://github.com/noctiro/nixos-config.git /etc/nixos.new &&
sudo mv -T /etc/nixos /etc/nixos.before-fleet &&
sudo mv -T /etc/nixos.new /etc/nixos &&
sudo install -d "$server_dir" &&
sudo cp /etc/nixos.before-fleet/hardware-configuration.nix "$server_dir/" &&
sudo install -m 0644 "$HOME/admin.pub" "$server_dir/admin.pub" &&
sudo cp /etc/nixos/hosts/server-site.example.nix "$server_dir/site.nix"
```

In the same session, run `sudoedit "$server_dir/site.nix"`: set the original `system.stateVersion` and preserve bootloader, networking, SSH port, and provider settings. If provider config lives in `provider.nix`, add `./provider.nix` to `imports`. [Server Configuration Example](../hosts/server-site.example.nix)

## Verify SSH & Activate

Ensure the cloud security group allows the SSH port. Keep the current SSH session open and test the new config:

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nix shell 'github:NixOS/nixpkgs/nixos-26.11#git' --command \
  nixos-rebuild test --impure --flake "/etc/nixos#$server_name"
```

From a second terminal on your workstation, test login with the matching private key (replace `VPS`; add `-p` for a custom port):

```bash
ssh -S none -o IdentitiesOnly=yes -i /path/to/admin root@VPS
```

Once login succeeds, return to the first session, set the config for next boot, and reboot:

```bash
sudo nixos-rebuild boot --impure --flake "/etc/nixos#$server_name" && sudo reboot
```

After reboot, verify login again with the same key. [Common Commands](../README.md#common-commands)
