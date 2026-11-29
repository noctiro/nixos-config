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

个人角色提供 Hermes CLI。`fleet.hermes.settings` 声明这台电脑上各个 Hermes profile 共用的字段，名称沿用 Hermes 的 YAML 格式。NBook 从机主配置继承 Webapp、150 轮上限和 `medium` 推理强度。桌面控制和离线虚拟机在 NBook 的主机配置中分别开启。[机主偏好](../../hosts/personal/noctiro.nix) · [NBook 功能选择](../../hosts/personal/NBook/default.nix)

切换系统配置后，Hermes 从 `/etc/hermes/config.yaml` 读取这些字段，优先于个人 `~/.hermes/config.yaml` 中的同名字段。其他字段可以继续用 Hermes CLI 设置。例如，可以在 Nix 中声明 `model.default`，并由个人 profile 提供模型凭据。Nix 生成的配置会进入可读的 Nix store，API 密钥和登录令牌保存在个人账户中。[配置模块](../../nixos/services/hermes/default.nix)

网关和 Webapp 在宿主机运行。新账户完成 `hermes setup` 后，用该账户运行 `hermes gateway install` 和 `hermes gateway start`。Hermes CLI 管理用户服务、选择 profile 并写入 `HERMES_HOME`。启用桌面控制或虚拟机时，NixOS 为 `fleet.personal.user` 的默认网关和独立 profile 网关指定当前 Nix 启动程序。修改 Webapp 监听或网关隔离设置后，切换系统配置，用 `hermes gateway restart` 重启默认网关，或用 `hermes -p work gateway restart` 重启指定 profile。运行 `hermes webapp` 打开网页。[网关配置](../../nixos/services/hermes/gateway.nix)

虚拟机模式会隔离网关的文件系统，并允许访问 `~/.hermes` 及其 `profiles/` 子目录。若某个网关用这个目录以外的 `HERMES_HOME`，可从 `systemctl --user list-unit-files 'hermes-gateway*.service'` 查到服务名，为它单独声明实际路径。例如，服务名为 `hermes-gateway-work.service` 时，设置 `fleet.hermes.gateway.profileHomes.hermes-gateway-work = "/srv/hermes/profiles/work";`。

NBook 还开启了 `fleet.hermes.sandboxes.enable`。其他具备 KVM 的 x86_64 个人电脑可在设置 `fleet.personal.user` 后启用它。该模块把 MCP 工具策略加入同一份声明，并通过专用系统账户按需管理离线虚拟机。默认镜像 `hermes-alpine:3.22.8` 包含 Bash、Python 3 和 Git。[沙箱服务](../../nixos/services/hermes/sandboxes.nix) · [工具策略](../../nixos/services/hermes/policy.nix) · [镜像配方](../../packages/hermes-sandbox-image.nix)

宿主机的文件交换目录是 `/var/lib/hermes-work`。例如，把项目放进它的 `demo` 子目录，然后告诉 Hermes：“用本地 Alpine 镜像创建测试机，把 `/var/lib/hermes-work` 挂到 `/work`，运行 `/bin/bash /work/demo/test.sh`，把报告写到 `/work/report.txt`。”报告会直接出现在宿主机的交换目录里。只需交换个别文件时，也可以让 Hermes 复制输入、取回结果。

一次性任务可用 `sandbox_run`，需要跨会话继续工作时用 `sandbox_create` 创建具名虚拟机。停止机器会保留它的磁盘，删除才会移除。多机任务可以让 Hermes 在 `build` 生成产物，用 `sandbox_fs_copy` 复制到 `verify` 验证，再把报告取回宿主机。[Microsandbox MCP 工具](https://github.com/superradcompany/microsandbox-mcp#available-tools)

用 `hermes mcp test microsandbox` 检查工具连接，`hermes webapp --status` 查看网页地址，`journalctl -b -u hermes-sandboxes` 查看管理服务日志。

### 操作当前 GNOME 桌面

NBook 启用了 `fleet.hermes.computerUse.enable`。CLI、Webapp、Telegram、微信、API、ACP 和定时任务都能通过 `computer_use` 操作同一个已登录桌面。驱动版本跟随 Hermes 锁定的版本，`cua-driver.service` 随图形会话启停。网关经该用户的 Unix socket 连接驱动。需要审批的动作仍由 Hermes 按入口处理。[桌面驱动配置](../../nixos/services/hermes/computer-use.nix)

只启用桌面控制时，上述入口的默认受管清单使用各入口的 Hermes 工具组合并加入 `computer_use`，网关保留普通用户的文件访问范围。Hermes 会用受管清单覆盖 profile 在该入口自选的工具。已有精简清单或依赖 Hermes 动态选取工具时，可在主机中设置 `fleet.hermes.settings.platform_toolsets = lib.mkForce { };`，再在需要的 profile 和入口启用 `computer_use`。也可以直接在 Nix 中设置 `fleet.hermes.settings.platform_toolsets.cli = [ "vision" "computer_use" ];` 等各入口的完整清单。启用虚拟机模式后，工具和宿主机访问限制由沙箱策略统一声明。[入口工具策略](../../nixos/services/hermes/policy.nix)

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
