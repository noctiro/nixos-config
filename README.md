# nixos-config

个人电脑和服务器的 NixOS 26.05 配置。部分桌面软件来自 `nixos-unstable-small`。[依赖版本](flake.lock)

## 主机与角色

| 用途 | 每台机器的目录 | 共用角色 | 指南 |
| --- | --- | --- | --- |
| 个人电脑 | `hosts/personal/<主机名>/`，如 [NBook](hosts/personal/NBook/default.nix) | [个人桌面](nixos/roles/personal.nix) | [使用桌面](docs/personal/desktop.md) · [安装 NBook](docs/personal/nbook.md) |
| 服务器 | `hosts/servers/<主机名>/` | [服务器](nixos/roles/server.nix) | [接入一台 VPS](docs/servers/vps.md) |

每台 VPS 或物理服务器都按自己的主机名建目录。目录名也是默认主机名，在两组中须唯一。`site.nix` 加载本机硬件或云平台设置，存在时 flake 就导出 `nixosConfigurations.<主机名>`。随仓库维护的单机配置写在同目录的 `default.nix`。[主机发现](hosts/default.nix)

## 修改配置

| 改动 | 位置 |
| --- | --- |
| 所有主机共用的设置 | [基础配置](nixos/roles/base.nix) |
| GNOME、输入法、字体和音频 | [`nixos/desktop/`](nixos/desktop/) |
| Kitty、Zed、Zsh、SSH 客户端、开发工具和游戏 | [`nixos/programs/`](nixos/programs/) |
| 进程调度、代理和远程登录 | [Ananicy 规则](nixos/services/ananicy/README.md) · [Mihomo](nixos/services/mihomo/) · [SSH 服务](nixos/services/ssh-server.nix) |
| 笔记本电源管理与系统安全策略 | [TLP](nixos/system/laptop-power.nix) · [AppArmor](nixos/system/apparmor/) |
| 登录账户与用户配置文件 | [`nixos/users/`](nixos/users/) |
| 软件包来源与本地打包 | [`packages/`](packages/) |
| 编译器、JDK 与项目开发环境 | [系统与开发 shell 共用的工具链](packages/toolchain.nix) · [开发 shell](devshells/) |

例如，只给 NBook 安装 `tree`，在主机配置中添加 `environment.systemPackages = [ pkgs.tree ];`。要给所有个人桌面安装它，把 `tree` 加入个人角色的 `inherit (pkgs)` 清单。个别主机可用 `fleet.apps.tree.enable = false;` 关闭它。LocalSend 使用 NixOS 自带的 `programs.localsend.enable` 开关。

在个人电脑的配置中设置 `fleet.personal.user`，即可为该账户部署 SSH、Kitty、Zed 和 Gradle 配置。登录 Shell、UID/GID 和管理员组由主机设置。其他 flake 也可导入 `nixosModules.personal` 或 `nixosModules.server` 复用角色。[可导入的模块](nixos/default.nix)

## 更新与回退

在目标主机上拉取配置。

```bash
sudo git -C /etc/nixos pull --ff-only
```

旧安装拉取后，将 `hosts/NBook/` 中的本机文件一并移到 `hosts/personal/NBook/`，或将原 `hosts/vps/` 目录移到 `hosts/servers/vps/`。

在主机上运行以下命令，`nixos-rebuild` 默认按当前主机名选择配置。`path:` 让 Nix 读取 Git 忽略的 `site.nix` 和硬件配置。

```bash
sudo nixos-rebuild switch --flake path:/etc/nixos
```

也可在路径后指定配置名，例如 `path:/etc/nixos#NBook`。要回退，运行 `sudo nixos-rebuild switch --rollback`，或在启动菜单选择上一代系统。

## 检查配置

在仓库根目录运行 `nix flake check`。`x86_64-linux` 上的检查涵盖 NBook 系统求值、个人角色在另一台电脑上的配置和服务器角色的安全策略。单独检查 NBook 求值可运行 `nix eval --raw .#checks.x86_64-linux.nbook-eval.drvPath`。[检查定义](checks/default.nix)

## 许可证

原创配置与文档采用 [`AGPL-3.0-only`](LICENSE)。
