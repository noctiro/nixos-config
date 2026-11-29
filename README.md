# nixos-config

个人电脑和服务器的 NixOS 26.11 配置。部分桌面软件来自 `nixos-unstable-small`。[依赖版本](flake.lock)

## 主机与角色

| 用途 | 每台机器的目录 | 共用角色 | 指南 |
| --- | --- | --- | --- |
| 个人电脑 | `hosts/personal/<主机名>/`，如 [NBook](hosts/personal/NBook/default.nix) | [个人桌面](nixos/roles/personal.nix) | [使用桌面](docs/personal/desktop.md) · [安装 NBook](docs/personal/nbook.md) |
| 服务器 | `hosts/servers/<主机名>/` | [服务器](nixos/roles/server.nix) | [接入一台 VPS](docs/servers/vps.md) |

每台 VPS 或物理服务器都按自己的主机名建目录。目录名也是默认主机名，在两组中须唯一。`site.nix` 加载本机硬件或云平台设置，存在时 flake 就导出 `nixosConfigurations.<主机名>`。随仓库维护的单机配置写在同目录的 `default.nix`。[主机发现](hosts/default.nix)

## 配置放在哪里

先确定哪些机器应当继承这项改动。全部机器的默认值放在基础角色，个人电脑和服务器的默认值各放在对应角色。某台机器才需要的功能由该机开启，可复用的实现按下表归档。[基础角色](nixos/roles/base.nix) · [个人角色](nixos/roles/personal.nix) · [服务器角色](nixos/roles/server.nix)

| 改动 | 维护位置 |
| --- | --- |
| 硬件、引导、磁盘布局和单机功能选择 | [NBook 主机配置](hosts/personal/NBook/default.nix) 选择游戏支持和 Hermes 桌面控制。[本机性能参数](hosts/personal/NBook/performance.nix) 设置编译并发与 zram 容量。实际磁盘标识和探测到的硬件由 `site.nix` 引入 |
| 机主的登录账户、权限、地区和应用偏好 | [noctiro 的配置](hosts/personal/noctiro.nix) 由其电脑按需导入，集中设置登录 Shell、UID/GID、管理员组、Nix 缓存镜像和 Bootvine。Hermes 工具、模型和 MCP 连接通过[个人 profile](docs/personal/desktop.md#hermes-工作区) 调整 |
| 个人电脑默认安装的软件 | [个人角色](nixos/roles/personal.nix)通过 `imports` 选择 Kitty、LibreWolf 等带配置的程序，通过 `fleet.apps` 清单选择 Chromium、Thunderbird 和 Hermes CLI 等软件包 |
| 单个程序的配置、默认文件关联、收藏或快捷键声明 | [`nixos/programs/`](nixos/programs/)，例如 [LibreWolf 的网页关联](nixos/programs/librewolf.nix) 和 [Kitty 的启动快捷键](nixos/programs/kitty/) |
| Wayland 会话、输入法、字体和音频 | [`nixos/desktop/`](nixos/desktop/) |
| GDM、GNOME 原生应用（Nautilus、Loupe）、收藏栏与快捷键的 dconf 设置 | [GNOME 模块](nixos/desktop/gnome.nix) |
| GNOME Shell 扩展的安装、启用和专属设置 | [扩展模块](nixos/desktop/gnome-extensions.nix)，包括 Copyous 的数据库设置 |
| 守护进程、socket、服务账户和运行策略 | [`nixos/services/`](nixos/services/)，例如 [Hermes 桌面驱动与网关](nixos/services/hermes/) 和 [Ananicy 进程规则](nixos/services/ananicy/README.md) |
| 可复用的系统策略 | 构建任务调度、BBR 和 zram 见[工作站性能配置](nixos/system/workstation-performance.nix)。电源和安全策略见 [TLP](nixos/system/laptop-power.nix) 和 [AppArmor](nixos/system/apparmor/) |
| 个人账户和受管用户文件的部署方式 | [`nixos/users/`](nixos/users/) |
| 软件包来源、版本和构建方式 | [`packages/`](packages/) |
| 项目的临时开发环境 | [`devshells/`](devshells/)，与系统开发工具共用 [工具链](packages/toolchain.nix) |

例如，noctiro 希望在自己的电脑上使用 `tree`，可以在机主配置中写 `fleet.apps.tree = pkgs.tree;`。所有个人电脑都需要时，把包名加入个人角色的清单，各机可用 `fleet.apps.tree.enable = false;` 关闭。可覆盖的默认关联按 MIME 类型使用 `lib.mkDefault`。关闭应用后，模块停止为它生成快捷键、收藏和默认关联。

设定 `fleet.personal.user` 后，个人角色为该账户部署 SSH、Kitty、Zed 和 Gradle 配置。其他 flake 可导入 `nixosModules.personal` 或 `nixosModules.server` 复用角色，也可导入 `nixosModules.desktop` 单独使用包含 GNOME、Kitty 和 `Super+T` 快捷键的桌面预设。[可导入的模块](nixos/default.nix)

## 更新与回退

用拥有 `/etc/nixos` 工作树的账户拉取配置。如果工作树属于 root，可在 root shell 中执行本节命令。

```bash
git -C /etc/nixos pull --ff-only
```

旧安装拉取后，将 `hosts/NBook/` 中的本机文件一并移到 `hosts/personal/NBook/`，或将原 `hosts/vps/` 目录移到 `hosts/servers/vps/`。

在目标主机上执行检查并切换系统。`nixos-rebuild` 默认按当前主机名选择配置。

```bash
nix flake check --impure /etc/nixos
nixos-rebuild switch --sudo --impure --flake /etc/nixos
```

Git flake 使用已登记文件的当前工作树，新建公共模块可用 `git add -N -- 文件路径` 登记。`--impure` 允许主机配置读取 `/etc/nixos/hosts/` 下由 Git 忽略的 `site.nix` 和它引用的文件。硬件配置和公钥可以在这里引用，私钥和令牌由服务在运行时读取。预览构建可将 `switch --sudo` 换成 `build`。[主机发现](hosts/default.nix)

要回退，运行 `sudo nixos-rebuild switch --rollback`，或在启动菜单选择上一代系统。

## 检查配置

在公共仓库根目录运行 `nix flake check`。在已安装的主机上加 `--impure`，检查也会求值本机的实际系统配置。`nbook-eval` 用模拟磁盘配置检查 NBook，`personal-role` 验证个人角色的默认值与覆盖，`hermes-features` 验证 Hermes 桌面驱动和网关启动程序，`server-security` 用虚拟机检查服务器的安全策略。[检查定义](checks/default.nix)

## 许可证

原创配置与文档采用 [`AGPL-3.0-only`](LICENSE)。
