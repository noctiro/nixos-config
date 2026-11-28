# 安装或重装 NBook

在固件中暂时关闭 Secure Boot，用 64 位 Intel/AMD 版 NixOS Minimal ISO 以 UEFI 模式启动。接入网络，Wi-Fi 可用 `nmtui` 连接。[下载 Minimal ISO](https://nixos.org/download/#nixos-iso)

**安装会清空目标 NVMe 整盘。** 先用 `lsblk -d -o NAME,MODEL,SIZE,TRAN,RM,RO` 核对磁盘。脚本会选择唯一一块可写、不可移除的 NVMe 盘。

```bash
git clone https://github.com/noctiro/nixos-config.git &&
  cd nixos-config &&
  sudo bash hosts/personal/NBook/install.sh
```

按提示设置 LUKS 解锁口令和 `noctiro` 的登录密码。脚本自动重启时拔掉安装 U 盘。[安装脚本](../../hosts/personal/NBook/install.sh)

## 启用 Secure Boot

1. 在固件中进入 Secure Boot 的 **Setup Mode**，保留 `dbx` 撤销列表。[Lanzaboote 固件设置指南](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/getting-started/enable-secure-boot.md)
2. 启动装好的 NixOS 并登录，运行 `sudo sbctl enroll-keys --microsoft` 注册密钥。
3. 重启后用 `bootctl status` 确认 `Secure Boot` 显示 `enabled (user)`。如果仍然关闭，在固件中启用 Secure Boot。

## 磁盘维护

Btrfs 以 `nodiscard` 挂载，`fstrim.timer` 每周通过 LUKS 向 NVMe 报告空闲块。已有系统首次启用 `allowDiscards` 后需重启一次，让新设置在解锁根盘时生效。[TRIM 配置](../../hosts/personal/NBook/storage.nix) · [子卷与挂载选项](../../hosts/personal/NBook/storage-layout.nix)

[个人桌面指南](desktop.md) · [更新与回退](../../README.md#更新与回退)
