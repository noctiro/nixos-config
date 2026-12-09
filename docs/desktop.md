# Personal Desktop

Workstations run GNOME on Wayland. Keyboard layouts come from `services.xserver.xkb`, Chinese input uses IBus Rime, and extensions are managed via `fleet.gnome.extensions`. [GNOME Config](../modules/personal/desktop/gnome.nix) · [Extensions & Settings](../modules/personal/desktop/gnome-extensions.nix)

## Desktop & Common Tools

| Purpose | Shortcut or Tool |
| --- | --- |
| Switch GNOME input source | `Super+Space` |
| Open Kitty | `Super+T` |
| Open new tab in current directory (Kitty) | `Ctrl+Shift+T` |
| Open new window in current tab (Kitty) | `Ctrl+Shift+Enter` |
| Search Zsh command history | `Ctrl+R` |
| Insert file path at prompt | `Ctrl+T` |
| Jump to a zoxide directory | `Ctrl+O` |
| Open current directory in Zed | `zeditor .` |
| Transfer files over LAN | LocalSend, TCP/UDP 53317 |

Zsh history is stored in `~/.local/share/zsh/history`; zoxide data is in `~/.local/share/zoxide/`. [Zsh Config](../modules/personal/shell/zsh.nix)

## Selecting a Java Version

Default JDK is Zulu 25; Zulu 21, 17, and 8 are also available. `fleet.development.zuluVersions` controls which JDKs Gradle and PrismLauncher see. [Java Config](../modules/personal/dev.nix)

From a Gradle Wrapper project root (replace `zulu21` with the version you need):

```bash
nix develop '/etc/nixos#zulu21' --command ./gradlew build
```

## Building OpenWrt

From the OpenWrt source root, enter the build shell with `nix develop '/etc/nixos#openwrt'`:

```bash
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig
make download -j"$(nproc)"
make -j"$(nproc)"
```

## Configuring the Mihomo Subscription

Create a root-owned regular file with `sudoedit /etc/mihomo-updater/subscription.url` containing one HTTPS subscription URL:

```bash
sudo chmod 0600 /etc/mihomo-updater/subscription.url
sudo systemctl start mihomo-config-update.service
```

Updates run four times daily. Check logs with `sudo journalctl -u mihomo-config-update.service -n 30`. Force a reapply even if unchanged with `sudo systemctl start mihomo-config-update-force.service`. [Updater](../modules/personal/mihomo/updater.nix)
