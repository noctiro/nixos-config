# 新 NixOS VPS 初始化

先用云平台的 NixOS 镜像或安装介质装好基础系统，确认网络和供应商控制台可用。

## 准备配置

从工作站上传管理员**公钥**。把 `USER@VPS` 换成当前的登录用户名与地址：

```bash
scp /path/to/admin.pub USER@VPS:admin.pub
```

登录 VPS，先克隆仓库，再替换 `/etc/nixos`，原配置保留在 `/etc/nixos.before-fleet`：

```bash
sudo nix --extra-experimental-features 'nix-command flakes' \
  shell 'github:NixOS/nixpkgs/nixos-26.05#git' --command \
  git clone https://github.com/noctiro/nixos-config.git /etc/nixos.new &&
sudo mv -T /etc/nixos /etc/nixos.before-fleet &&
sudo mv -T /etc/nixos.new /etc/nixos &&
sudo cp /etc/nixos.before-fleet/hardware-configuration.nix /etc/nixos/hosts/vps/ &&
sudo install -m 0644 "$HOME/admin.pub" /etc/nixos/hosts/vps/admin.pub
```

用 `sudoedit /etc/nixos/hosts/vps/site.nix` 创建文件。保留旧 `configuration.nix` 中的 `system.stateVersion`、引导器、网络和云平台设置。需要单独维护供应商选项时，写入同目录下的 `provider.nix` 并加入 `imports`。

```nix
{
  imports = [ ./hardware-configuration.nix ];
  users.users.root.openssh.authorizedKeys.keyFiles = [ ./admin.pub ];
  system.stateVersion = "26.05";
}
```

## 测试并启用

确认云平台安全组开放 SSH 端口。保留当前会话和控制台，先临时启用配置：

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nixos-rebuild test --flake 'path:/etc/nixos#vps'
```

另开终端，用对应私钥确认能以 `root` 登录。测试通过后设置下次启动的配置并重启：

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nixos-rebuild boot --flake 'path:/etc/nixos#vps' && sudo reboot
```

重启后再次确认公钥登录。后续按[更新与回退](../README.md#更新与回退)操作。
