# nixos-config

个人 GNOME 桌面和 NixOS VPS 配置。使用 NixOS 26.05 和 Home Manager 26.05，部分桌面应用来自 `nixos-unstable-small`。版本见 [`flake.lock`](flake.lock)。

## 安装指南

- [全新安装 NBook](hosts/NBook/README.md)：LUKS、Btrfs 和 Secure Boot。
- [首次启动与个人环境](docs/personal.md)：Home Manager、SSH 和应用数据恢复。
- [新 NixOS VPS 初始化](docs/servers.md)：SSH 公钥登录、防火墙和 Fail2ban。

## 仓库结构

| 路径 | 内容 |
| --- | --- |
| [`hosts/`](hosts/) | NBook 和 VPS 的主机模板。 |
| [`profiles/`](profiles/) | 基础、个人桌面与服务器角色。桌面应用清单见 [`profiles/personal/apps.nix`](profiles/personal/apps.nix)。 |
| [`modules/`](modules/) | GNOME、开发环境、游戏和 [Ananicy 进程规则](modules/ananicy/README.md)等可复用模块。 |
| [`packages/`](packages/) | 软件包定义与桌面软件来源选择。 |
| [`checks/`](checks/) | 服务器安全测试。 |

## 部署与回退

按安装指南创建 `hosts/<主机名>/site.nix` 和 `hardware-configuration.nix`。这些本机文件由 `.gitignore` 排除，部署时用 `path:` 读取。以 NBook 为例：

```bash
sudo nixos-rebuild test --flake 'path:/etc/nixos#NBook'
sudo nixos-rebuild switch --flake 'path:/etc/nixos#NBook'
```

用 `sudo nixos-rebuild switch --rollback` 回退，或在启动菜单选择上一代次。

## 开发与检查

- `nix develop .#zulu21`：进入 Java 开发环境，也提供 `zulu8`、`zulu17` 和 `zulu25`。
- `nix develop .#openwrt`：进入 OpenWrt 固件构建环境。
- `nix flake check`：在 `x86_64-linux` 上运行 `server-security`。

## 许可证

原创配置与文档采用 [`AGPL-3.0-only`](LICENSE)。
