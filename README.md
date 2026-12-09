# nixos-config

自用的 NixOS 26.11 配置，管理个人电脑和服务器（部分桌面软件跟随 `nixos-unstable-small`）。

## 目录结构

- `modules/`：按用途拆开，桌面和服务器互不干扰
  - `common/`：所有机器都会用到的基础配置（Nix 设置、防火墙、常用 CLI、AppArmor）
  - `server/`：服务器共用配置（在 `common/` 基础上加 SSH、fail2ban、nftables）
  - `personal/`：个人桌面共用配置，以及按需开启的模块（游戏、笔记本、Secure Boot、Btrfs+LUKS）
- `hosts/`：每台机器一个目录（`hosts/<主机名>/`），以及机主个人配置（`hosts/noctiro.nix`）
- `packages/`：第三方软件源（`nixos-unstable-small` 等）和自己打的包
- `lib/`：复用的辅助函数（磁盘分区模板、开发工具链）
- `devshells/`：临时用的开发环境（不同版本的 JDK、OpenWrt 构建环境）
- `checks/`：快速求值检查，确认 NBook 和服务器配置都能正常评估

## 约定

1. **机器怎么接入**：在 `hosts/<主机名>/` 下放一个 `site.nix`，flake 就会自动把它识别成一台主机（同时加载同目录的 `default.nix`，如果有的话），目录名就是默认主机名。
2. **明确写清用途**：每台机器在自己的 `default.nix` 或 `site.nix` 里直接导入 `nixosModules.personal` 或 `nixosModules.server`，不靠目录名或默认规则去猜。
3. **本机信息不入库**：硬件配置、磁盘 ID、云厂商设置、SSH 公钥这些跟具体机器绑定的内容，都放在 Git 忽略的 `hosts/<主机名>/site.nix` 和 `hardware-configuration.nix` 里，构建时加 `--impure` 读取。密钥和订阅链接只在系统运行时读取，不写进配置。
4. **软件开关**：桌面软件统一走 `fleet.apps.<名称>` 管理；某台机器不需要某个软件时，设 `enable = false` 就会把软件、快捷键、收藏和默认打开方式一起关掉。
5. **模块导出**：[modules/default.nix](modules/default.nix) 只对外提供 3 套基础配置（`common`、`server`、`personal`）和 4 个可选模块（`gaming`、`laptop`、`secureBoot`、`btrfsLuks`），需要什么再按主机拼装。

## 常用命令

仓库根目录提供 [`justfile`](justfile)（已随 `common` 模块安装 `just`）：

```bash
# 查看所有任务
just

# 检查配置
just check

# 构建 / 临时测试 / 设为下次启动 / 立即切换（默认当前主机，也可传主机名）
just build
just test
just boot
just switch

# 更新 flake.lock（不传参数则更新全部输入）
just update
just update nixpkgs
```

未安装 `just` 时可直接运行底层命令：

```bash
nix flake check --impure /etc/nixos
nixos-rebuild switch --sudo --impure --flake /etc/nixos
```

文档：[桌面使用](docs/desktop.md) · [NBook 安装](docs/nbook.md) · [VPS 接入](docs/vps.md)

## 许可证

原创配置与文档采用 [`AGPL-3.0-or-later`](LICENSE)。
