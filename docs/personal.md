# 首次启动与个人环境

完成 [NBook 安装](../hosts/NBook/README.md)后，直接登录 `noctiro`。系统配置已克隆到 `/etc/nixos`，后续按[更新与回退](../README.md#更新与回退)操作。

## 桌面与常用工具

- GNOME 使用 Wayland；X11 应用通过 Xwayland 运行。按 `Super+Space` 切换键盘输入，按 `Super+T` 打开 Kitty。扩展由 `fleet.gnome.extensions` 管理。[GNOME 配置](../modules/desktop/gnome.nix)
- Kitty 中用 `Ctrl+Shift+T` 开新标签、`Ctrl+Shift+Enter` 开新窗口。用 `zeditor .` 打开当前目录。[Kitty](../modules/apps/kitty/config.nix) · [Zed](../modules/apps/zed/config.nix)
- LocalSend 使用 TCP/UDP 53317。应用与字体清单分别见[应用配置](../profiles/personal/apps.nix)和[字体配置](../modules/desktop/fonts/default.nix)。
- [Ananicy 进程规则](../modules/ananicy/README.md)按用途分组，为桌面、音频、后台下载和编译进程设置优先级。
- Zsh 用 `Ctrl+R` 搜索历史、`Ctrl+T` 插入路径、`Ctrl+O` 从 zoxide 选择目录。历史位于 `~/.local/share/zsh/history` 和 `~/.local/share/zoxide/`。[Shell 配置](../modules/shell/)
- Azul Zulu 默认提供 25、21、17、8。开发 shell 提供 `zulu8`、`zulu17`、`zulu21`、`zulu25`，可在项目目录运行：

```bash
nix develop 'path:/etc/nixos#zulu21' --command ./gradlew build
```

OpenWrt 项目在源码根目录进入专用开发 shell，再运行构建：

```bash
nix develop 'path:/etc/nixos#openwrt'
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig
make download -j"$(nproc)"
make -j"$(nproc)"
```

## Mihomo 与系统服务

将 HTTPS 订阅地址写入 `/etc/mihomo-updater/subscription.url`。启动更新服务：

```bash
sudo systemctl start mihomo-config-update.service
sudo journalctl -u mihomo-config-update.service -n 30
```

定时器每天更新四次。配置校验失败时保留旧文件；新配置启动失败时恢复旧文件并重启。需要强制更新时运行 `sudo systemctl start mihomo-config-update-force.service`。[Mihomo 配置](../modules/mihomo/) · [更新器](../modules/mihomo/updater.nix)

## 迁移旧配置

从 Home Manager 版切换到 NixOS 原生配置，或回退到旧版前，以 `noctiro` 执行一次。只移除托管链接，不改手写配置、SSH 密钥或历史。

```bash
config_dir="$HOME/.config"
for file in "$HOME/.zshenv" "$HOME/.gitconfig" "$HOME/.ssh/config" "$HOME/.gradle/gradle.properties" \
  "$config_dir"/zsh/.{zshenv,zprofile,zshrc,zlogin,zlogout} \
  "$config_dir/git/config" "$config_dir/kitty/kitty.conf" "$config_dir/zed/settings.json" \
  "$config_dir/environment.d/10-home-manager.conf"; do
  case "$(readlink -- "$file")" in
    /nix/store/*-home-manager-files/*|/etc/nixos-personal/*) rm -- "$file" ;;
  esac
done
```

切换后重新登录，SSH、Kitty、Zed 和 Gradle 的配置由[用户级 tmpfiles](../modules/user-files.nix)部署。
