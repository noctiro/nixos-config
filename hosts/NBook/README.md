# 安装或重装 NBook

已安装的 NBook [直接更新](../../README.md#更新与回退)。以下只用于全新安装，**会清空目标 NVMe**。

暂时关闭 Secure Boot，用 [NixOS Minimal ISO](https://nixos.org/download/#nixos-iso)（64-bit Intel/AMD）以 UEFI 模式启动并联网（Wi-Fi 用 `nmtui`）。

```bash
git clone https://github.com/noctiro/nixos-config.git &&
  cd nixos-config && sudo bash hosts/NBook/install.sh
```

[脚本](install.sh)检测唯一一块可写的非可移除 NVMe，从当前 Git 提交生成本机配置并在清盘前评估。Disko 和安装器使用同一份配置。确认 Disko 显示的目标盘，设置 LUKS 口令和 `noctiro` 登录密码，重启时拔掉 USB。

**重新启用 Secure Boot**：按 [Lanzaboote 指南](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/getting-started/enable-secure-boot.md) 进入固件 **Setup Mode**（不要清空 `dbx`），再在 NixOS 中运行 `sudo sbctl enroll-keys --microsoft` 并重启。若固件没有自动启用 Secure Boot，再手动打开。

## 磁盘维护

[Btrfs 子卷与挂载选项](storage-layout.nix)集中定义。加密根盘每周运行 `fstrim`，不启用 Btrfs 自动 discard。TRIM 可能暴露哪些磁盘块未使用，但不会暴露文件明文。

[桌面与常用工具](../../docs/personal.md#桌面与常用工具)
