# 个人桌面

个人电脑使用 GNOME Wayland 会话。键盘布局取自主机的 `services.xserver.xkb`，中文输入使用 IBus Rime。扩展由 `fleet.gnome.extensions` 管理。[GNOME 配置](../../nixos/desktop/gnome.nix) · [扩展与设置](../../nixos/desktop/gnome-extensions.nix)

## 桌面与常用工具

| 用途 | 快捷键或工具 |
| --- | --- |
| 切换 GNOME 输入源 | `Super+Space` |
| 打开 Kitty | `Super+T` |
| 在 Kitty 当前目录新开标签页 | `Ctrl+Shift+T` |
| 在 Kitty 当前标签页新开终端 | `Ctrl+Shift+Enter` |
| 在 Zsh 中搜索命令历史 | `Ctrl+R` |
| 把文件路径插入命令行 | `Ctrl+T` |
| 从 zoxide 记录中选择目录并跳转 | `Ctrl+O` |
| 用 Zed 打开当前目录 | `zeditor .` |
| 在局域网传输文件 | LocalSend，TCP/UDP 53317 |

Zsh 命令历史默认保存在 `~/.local/share/zsh/history`，zoxide 的目录记录位于 `~/.local/share/zoxide/`。[Zsh 配置](../../nixos/programs/zsh/)

## 选择 Java 版本

个人桌面默认使用 Zulu 25，也提供 21、17 和 8。`fleet.development.zuluVersions` 决定 Gradle 可发现的 JDK 和 PrismLauncher 可选的运行时。[Java 配置](../../nixos/programs/development/)

在有 Gradle Wrapper 的项目根目录运行以下命令，用 JDK 21 构建。其他版本可将 `zulu21` 换成 `zulu8`、`zulu17` 或 `zulu25`。

```bash
nix develop '/etc/nixos#zulu21' --command ./gradlew build
```

## 构建 OpenWrt

在 OpenWrt 源码根目录运行 `nix develop '/etc/nixos#openwrt'`，然后在打开的 shell 中更新 feeds、选择配置并构建固件。

```bash
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig
make download -j"$(nproc)"
make -j"$(nproc)"
```

## 配置 Mihomo 订阅

用 `sudoedit /etc/mihomo-updater/subscription.url` 创建 root 所有的普通文件，填入一行 HTTPS 订阅地址。保存后设置权限并启动更新。

```bash
sudo chmod 0600 /etc/mihomo-updater/subscription.url
sudo systemctl start mihomo-config-update.service
```

定时器默认每天更新四次。用 `sudo journalctl -u mihomo-config-update.service -n 30` 查看更新日志。要重新应用内容相同的订阅，运行 `sudo systemctl start mihomo-config-update-force.service`。[更新器](../../nixos/services/mihomo/updater.nix)
