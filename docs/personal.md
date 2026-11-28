# 首次启动与个人环境

完成 [NBook 全新安装](../hosts/NBook/README.md)并首次登录后，配置已启用 GNOME、Home Manager、个人应用和开发工具。用户是 `noctiro`，主机 flake 位于 `/etc/nixos`。

## 检查安装

```bash
nixos-version
sudo nixos-rebuild list-generations
systemctl status home-manager-noctiro.service
```

首次启动后等待 Home Manager 服务完成。配置文件冲突时，先将冲突文件移出目标路径，再运行：

```bash
sudo systemctl restart home-manager-noctiro.service
```

修改配置后先临时激活，再设为当前系统：

```bash
sudo nixos-rebuild test --flake 'path:/etc/nixos#NBook'
sudo nixos-rebuild switch --flake 'path:/etc/nixos#NBook'
```

## 恢复个人数据

从备份恢复以下数据；Home Manager 管理的配置由系统生成。

- **项目**：恢复源码到 `~/Projects`。保留 `flake.lock`、包管理器锁文件和本地补丁；按各项目的清单重建 `.venv`、`node_modules` 和编译输出。
- **SSH**：从加密备份恢复 `~/.ssh/` 下的 `conf.d/`、`keys/`、`known_hosts` 和自用 `tools/`。Home Manager 的 `~/.ssh/config` 加载 `conf.d/*.conf`；私钥放在 `keys/`，权限 `0600`，`~/.ssh/` 和 `keys/` 权限 `0700`。
- **Tabby**：需要恢复界面和连接时，从备份恢复 `~/.config/tabby/config.yaml`。SSH 密钥路径调整后，检查 Tabby 仍可使用配置中的主机别名。
- **Rime**：把备份中的配置、词库和万象资源恢复到 `~/.config/ibus/rime/`，合并个人 `*.custom.yaml` 后由 IBus Rime 重新生成缓存。
- **字体**：将备份字体解压到用户字体目录，再刷新缓存：

```bash
fontdir=$HOME/.local/share/fonts
install -d "$fontdir"
tar --zstd -xf /path/to/desktop-fonts.tar.zst -C "$fontdir"
fc-cache -f "$fontdir"
```

- **应用数据**：按需恢复 CC Switch 的 `~/.cc-switch/`、Prism Launcher 实例，以及 Element 的设备验证或恢复密钥。先验证 Element 新设备能读取旧加密消息，再退出旧设备。
- **Mihomo**：恢复 `/etc/mihomo/config.yaml`、订阅地址、本地规则和代理数据。配置与订阅文件由 root 持有，权限设为 `0600`。

## 桌面与常用工具

- GNOME 使用 Wayland；X11 应用通过 Xwayland 运行。按 `Super+Space` 切换键盘输入，按 `Super+T` 打开 Kitty。扩展由 `fleet.gnome.extensions` 管理。[GNOME 配置](../modules/desktop/gnome.nix)
- Kitty 中用 `Ctrl+Shift+T` 开新标签、`Ctrl+Shift+Enter` 开新窗口。用 `zeditor .` 打开当前目录。[Kitty](../modules/apps/kitty/home.nix) · [Zed](../modules/apps/zed/home.nix)
- LocalSend 使用 TCP/UDP 53317。应用与字体清单分别见[应用配置](../profiles/personal/apps.nix)和[字体配置](../modules/desktop/fonts/default.nix)。
- [Ananicy 进程规则](../modules/ananicy/README.md)按用途分组，为桌面、音频、后台下载和编译进程设置优先级。
- Zsh 用 `Ctrl+R` 搜索历史、`Ctrl+T` 插入路径、`Ctrl+O` 从 zoxide 选择目录。历史位于 `~/.local/share/zsh/history` 和 `~/.local/share/zoxide/`。[Shell 配置](../profiles/personal/home/shell.nix)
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
