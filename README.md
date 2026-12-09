# nixos-config

个人电脑和服务器的 NixOS 26.11 配置。部分桌面软件来自 `nixos-unstable-small`。[依赖版本](flake.lock)

## 主机与角色

| 用途 | 每台机器的目录 | 共用角色 | 指南 |
| --- | --- | --- | --- |
| 个人电脑 | `hosts/personal/<主机名>/`，如 [NBook](hosts/personal/NBook/default.nix) | [个人桌面](nixos/roles/personal.nix) | [使用桌面](docs/personal/desktop.md) · [安装 NBook](docs/personal/nbook.md) |
| 服务器 | `hosts/servers/<主机名>/` | [服务器](nixos/roles/server.nix) | [接入一台 VPS](docs/servers/vps.md) |

目录名是默认主机名，须在两组中唯一。Flake 为含 `site.nix` 的目录导出 `nixosConfigurations.<主机名>`，并加载同目录的 `default.nix`（如有）。[主机发现](hosts/default.nix)

`--impure` 允许读取 `/etc/nixos/hosts/` 下 Git 忽略的 `site.nix` 及其引用文件，用于引入本机硬件、磁盘标识、云平台设置和公钥。私钥和令牌由服务在运行时读取。

## 配置放在哪里

| 改动 | 维护位置 |
| --- | --- |
| 所有主机的默认值 | [基础角色](nixos/roles/base.nix) |
| 引导、磁盘布局和单机功能 | [NBook 主机目录](hosts/personal/NBook/) · [编译并发与 CPU、I/O 调度](hosts/personal/NBook/performance.nix) |
| 机主的登录账户、权限、地区、Nix 缓存镜像和应用偏好 | [noctiro 的配置](hosts/personal/noctiro.nix) |
| 个人电脑默认软件 | [个人角色](nixos/roles/personal.nix)用 `imports` 加载程序模块，用 `fleet.apps` 选择软件包 |
| 程序配置及其默认文件关联、收藏和快捷键 | [`nixos/programs/`](nixos/programs/) |
| Wayland 会话、输入法、字体和音频 | [`nixos/desktop/`](nixos/desktop/) |
| GDM、GNOME 原生应用和 dconf 设置 | [GNOME 模块](nixos/desktop/gnome.nix) |
| GNOME Shell 扩展 | [扩展模块](nixos/desktop/gnome-extensions.nix) |
| 守护进程、socket、服务账户和运行策略 | [`nixos/services/`](nixos/services/) · [Ananicy 规则](nixos/services/ananicy/README.md) |
| 构建调度、BBR、zram、内存保护、电源和安全策略 | [工作站性能](nixos/system/workstation-performance.nix) · [TLP](nixos/system/laptop-power.nix) · [AppArmor](nixos/system/apparmor/) |
| 用户配置的部署 | [`nixos/users/`](nixos/users/)，`fleet.personal.user` 指定 SSH、Kitty、Zed 和 Gradle 配置的账户 |
| 软件包来源、版本和构建方式 | [`packages/`](packages/) |
| 由 uv2nix 打包的命令行工具 | [`packages/uv-tools/`](packages/uv-tools/README.md) |
| 项目的临时开发环境 | [`devshells/`](devshells/)，与系统开发工具共用 [工具链](packages/toolchain.nix) |

在机主配置中用 `fleet.apps.tree = pkgs.tree;` 添加软件。仓库维护的额外软件包来自 `packages/default.nix`，个人角色和机主配置都可以通过 `extraPackages` 把它们加入 `fleet.apps`。单机可用 `fleet.apps.<名称>.enable = false;` 停用应用及其快捷键、收藏和默认关联。默认 MIME 关联可用 `lib.mkDefault` 声明以便覆盖。

其他 flake 可导入 `nixosModules.personal`、`nixosModules.server` 或桌面预设 `nixosModules.desktop`（GNOME 和 Kitty）。[模块导出](nixos/default.nix)

## 更新与回退

用 `/etc/nixos` 工作树的所有者拉取配置。

```bash
git -C /etc/nixos pull --ff-only
```

旧安装拉取后，将 `hosts/NBook/` 的本机文件移到 `hosts/personal/NBook/`，或将 `hosts/vps/` 移到 `hosts/servers/vps/`。

在目标主机检查实际配置并切换。`nixos-rebuild` 默认按当前主机名选配置。

```bash
nix flake check --impure /etc/nixos
nixos-rebuild switch --sudo --impure --flake /etc/nixos
```

预览构建时将 `switch --sudo` 换成 `build`。回退用 `sudo nixos-rebuild switch --rollback`，或在启动菜单选择上一代系统。

## 检查配置

在公共仓库根目录运行 `nix flake check`。Git flake 读取已登记文件的工作树内容，新建公共模块可用 `git add -N -- 文件路径` 登记。

检查使用模拟磁盘配置求值 NBook，验证个人角色的默认值与覆盖，并在虚拟机中检验服务器安全策略。[检查定义](checks/default.nix)

## 许可证

原创配置与文档采用 [`AGPL-3.0-only`](LICENSE)。
