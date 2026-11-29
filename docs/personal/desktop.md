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

## Hermes 工作区

个人角色安装 Hermes CLI，并为机主已有的网关配置当前 Nix 版本的启动程序和命令搜索路径。是否启用 GNOME 桌面控制由各主机选择。NBook 的 `/etc/hermes/config.yaml` 只声明 `computer_use.native_wayland`。Hermes 默认选用 CUA，本地终端后端默认连接宿主机桌面。[NBook 功能选择](../../hosts/personal/NBook/default.nix) · [配置模块](../../nixos/services/hermes/default.nix)

工具开关、MCP 连接、模型、推理强度和 Webapp 设置由各自的 Hermes profile 保存。默认配置文件是 `~/.hermes/config.yaml`。用 `hermes tools` 选择入口并调整工具，用 `hermes tools --summary` 查看结果。CLI 和 Webapp 共用 CLI 工具选择，消息平台、API、ACP 和定时任务可分别设置。NBook 使用本地终端后端，启用的终端、文件和代码执行工具使用当前账户的宿主机权限。

新账户完成 `hermes setup` 后，用 `hermes gateway install` 和 `hermes gateway start` 启动网关。要打开网页版，运行 `hermes config set webapp.enabled true`、`hermes gateway restart`，然后运行 `hermes webapp`。其他 profile 可用 `hermes -p work gateway restart` 重启自己的网关。[网关配置](../../nixos/services/hermes/gateway.nix)

### 操作当前 GNOME 桌面

NBook 启用了 `fleet.hermes.computerUse.enable`，`cua-driver.service` 随图形会话启停。需要操作当前桌面的入口在 Hermes 中启用 `computer_use`。网关通过用户的 Unix socket 连接驱动，操作审批由 Hermes 按入口处理。[桌面驱动配置](../../nixos/services/hermes/computer-use.nix)

在 Hermes 中说“截取当前整个桌面”，或“找到 LibreWolf 的窗口，列出它提供的控件”。整屏截图使用 GNOME 的截图门户。原生应用的按钮和 LibreWolf 的网页按钮只要提供 AT-SPI 无障碍信息，就可以按名称操作。

`hermes computer-use doctor` 在 NBook 的 GNOME 51 上会把 `wayland_backend` 标为失败。上游用于定位和激活目标窗口的 WinRects 扩展仅支持 GNOME 45–49。驱动无法确认目标窗口时会拒绝按前台像素坐标点击，自绘控件也会因此受限。[上游 GNOME 兼容说明](https://github.com/trycua/cua/blob/cua-driver-rs-v0.52.0/libs/cua-driver/wayland-helper/README.md#gnome-shell-compatibility)

用 `hermes computer-use status` 检查驱动版本，`systemctl --user status cua-driver` 查看当前图形会话的驱动服务。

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
