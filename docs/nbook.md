# Installing or Reinstalling NBook

Disable Secure Boot in firmware and boot the 64-bit Intel/AMD NixOS Minimal ISO in UEFI mode. Connect to the network (`nmtui` for Wi-Fi). [Download Minimal ISO](https://nixos.org/download/#nixos-iso)

Requires exactly one writable, non-removable NVMe drive. **Wipes the entire disk.** Verify the target drive first with `lsblk -d -o NAME,MODEL,SIZE,TRAN,RM,RO`.

```bash
git clone https://github.com/noctiro/nixos-config.git &&
  cd nixos-config &&
  sudo bash hosts/NBook/install.sh
```

Set the LUKS passphrase and `noctiro` password when prompted. Unplug the USB drive on automatic reboot. [Install Script](../hosts/NBook/install.sh)

## Enabling Secure Boot

1. Put Secure Boot into **Setup Mode** in firmware while keeping `dbx`. [Lanzaboote Firmware Setup Guide](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/getting-started/enable-secure-boot.md)
2. Boot into NixOS, log in, and run `sudo sbctl enroll-keys --microsoft`.
3. Reboot and verify `bootctl status` shows `Secure Boot: enabled (user)`. If not, enable Secure Boot in firmware.

## Disk Maintenance

Btrfs uses `nodiscard`; `fstrim.timer` trims free blocks through LUKS weekly. On existing installs, reboot once after enabling `allowDiscards` for it to take effect on root unlock. [Btrfs+LUKS Module](../modules/personal/btrfs-luks.nix) · [Disko Layout](../lib/btrfs-luks.nix)

[Personal Desktop Guide](desktop.md) · [Common Commands](../README.md#common-commands)
