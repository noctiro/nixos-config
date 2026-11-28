# 新 NixOS VPS 初始化

本指南把一台刚装好基础 NixOS 的 VPS 接入本 flake。可使用云平台提供的 NixOS 镜像，或按供应商文档从 NixOS 安装介质安装。启用前必须能使用供应商控制台恢复主机，并确认基础系统网络可用。

## 准备配置

从已备份的仓库目录和管理员公钥所在的工作站执行以下命令，将它们复制到 VPS。把 `USER` 和 `VPS` 换成供应商提供的登录用户名与地址：

```bash
scp -r /path/to/nixos-config USER@VPS:/tmp/nixos-config
scp /path/to/admin.pub USER@VPS:/tmp/admin.pub
```

登录 VPS 后，在当前 NixOS 自动生成的配置中备份硬件与主机设置，再把 flake 放到 `/etc/nixos`：

```bash
test -f /tmp/nixos-config/flake.nix
sudo cp -a /etc/nixos /etc/nixos.before-fleet
sudo cp -a /tmp/nixos-config/. /etc/nixos/
sudo install -d /etc/nixos/hosts/vps
sudo cp /etc/nixos.before-fleet/hardware-configuration.nix /etc/nixos/hosts/vps/
sudo install -m 0644 /tmp/admin.pub /etc/nixos/hosts/vps/admin.pub
```

查看原始 `/etc/nixos.before-fleet/configuration.nix`，将仍需保留的供应商网络、网卡、静态 IP 和云平台设置合并到 `hosts/vps/site.nix`，或放入 `hosts/vps/provider.nix` 并从 `site.nix` 导入。不要直接沿用会导入仓库根目录硬件文件的旧 `configuration.nix`。把管理员的**公钥**放到 `/etc/nixos/hosts/vps/admin.pub`；不要复制 SSH 私钥。

使用 `sudoedit /etc/nixos/hosts/vps/site.nix` 创建文件。将 `system.stateVersion` 改为原始 `/etc/nixos.before-fleet/configuration.nix` 中生成的值，不要因为当前 flake 使用 26.05 而更改它：

```nix
{
  imports = [
    ./hardware-configuration.nix
    ./provider.nix
  ];

  users.users.root.openssh.authorizedKeys.keyFiles = [ ./admin.pub ];
  system.stateVersion = "26.05";
}
```

如果没有单独的 `provider.nix`，从 `imports` 中删掉该项。仓库模板 `hosts/vps/default.nix` 会导入服务器角色；有 `site.nix` 后，flake 才会生成 `.#vps`。

## 测试并启用

确认供应商安全组允许 SSH 端口，保留当前 SSH 会话和控制台。先临时测试：

```bash
sudo nixos-rebuild test --flake 'path:/etc/nixos#vps'
```

另开 SSH 会话，确认公钥登录、网络、管理员权限和防火墙规则正常。通过测试后设置下次启动配置并重启：

```bash
sudo nixos-rebuild boot --flake 'path:/etc/nixos#vps'
sudo reboot
```

重启后再次确认 SSH 与 sudo 可用，再关闭旧会话。更改 SSH 端口时，先在 NixOS 和云平台安全组同时开放新旧端口；确认新端口可用后再关闭旧端口。查看服务日志：

```bash
sudo journalctl -b -u sshd -u fail2ban
```
