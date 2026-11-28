# nixos-config

个人 GNOME 桌面和 NixOS VPS 配置。基于 NixOS 26.05，部分桌面应用来自 `nixos-unstable-small`。版本见 [`flake.lock`](flake.lock)。

## 安装与重装

- **NBook**（本机）：已装好就[直接更新](#更新与回退)；清盘重装用 [Minimal ISO 安装脚本](hosts/NBook/README.md)。
- **VPS**：[接入已有 NixOS](docs/servers.md)。

## 仓库结构

| 路径 | 内容 |
| --- | --- |
| [`hosts/`](hosts/) | 选择角色，配置硬件、磁盘、引导和本机差异。 |
| [`profiles/`](profiles/) | 组合功能模块，设置基础、个人桌面与服务器的默认值。桌面应用清单见 [`profiles/personal/apps.nix`](profiles/personal/apps.nix)。 |
| [`modules/`](modules/) | 实现 GNOME、Shell、SSH、开发环境等功能；应用配置与应用模块放在一起。 |
| [`packages/`](packages/) | 软件包定义与桌面软件来源选择。 |
| [`checks/`](checks/) | 服务器安全测试。 |

导入方向为 `hosts → profiles → modules`。主机也可直接选用模块，例如 NBook 单独启用笔记本电源管理和游戏支持。模块不反向导入角色或主机。

## 更新与回退

安装后仓库位于 `/etc/nixos`。从 Home Manager 版升级时，拉取后、切换前按[迁移说明](docs/personal.md#迁移旧配置)清理旧链接。NBook 日常更新：

```bash
sudo git -C /etc/nixos pull --ff-only
sudo nixos-rebuild switch --flake 'path:/etc/nixos#NBook'
```

保留 `path:` 以读取本机配置。回退用 `sudo nixos-rebuild switch --rollback`，或在启动菜单选择上一代次。VPS 更新见[服务器指南](docs/servers.md#测试并启用)。

已安装的 NBook 不用重分区，也不用改 `site.nix`。首次启用[定期 TRIM](hosts/NBook/README.md#磁盘维护)后重启一次。

## 开发与检查

- `nix develop .#zulu21`：进入 Java 开发环境，也提供 `zulu8`、`zulu17` 和 `zulu25`。
- `nix develop .#openwrt`：进入 OpenWrt 固件构建环境。
- `nix flake check`：在 `x86_64-linux` 上运行 `server-security`。

## 许可证

原创配置与文档采用 [`AGPL-3.0-only`](LICENSE)。
