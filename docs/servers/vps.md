# 将一台 VPS 接入服务器配置

从已有的 NixOS VPS 开始。确认能登录服务器并打开云平台控制台。每台 VPS 在 `hosts/servers/` 下有自己的目录，共用服务器角色。[服务器配置](../../nixos/roles/server.nix)

## 准备配置

在工作站上传管理员公钥。将 `/path/to/admin.pub` 和 `USER@VPS` 换成公钥路径和当前的 SSH 登录地址。

```bash
scp /path/to/admin.pub USER@VPS:admin.pub
```

登录 VPS。以下命令以当前短主机名建立目录，将原配置备份到 `/etc/nixos.before-fleet`。也可以在第一行给这台服务器指定唯一名称。

```bash
server_name=$(hostname -s)
server_dir="/etc/nixos/hosts/servers/$server_name"
sudo nix --extra-experimental-features 'nix-command flakes' \
  shell 'github:NixOS/nixpkgs/nixos-26.11#git' --command \
  git clone https://github.com/noctiro/nixos-config.git /etc/nixos.new &&
sudo mv -T /etc/nixos /etc/nixos.before-fleet &&
sudo mv -T /etc/nixos.new /etc/nixos &&
sudo install -d "$server_dir" &&
sudo cp /etc/nixos.before-fleet/hardware-configuration.nix "$server_dir/" &&
sudo install -m 0644 "$HOME/admin.pub" "$server_dir/admin.pub" &&
sudo cp /etc/nixos/hosts/servers/site.example.nix "$server_dir/site.nix"
```

在同一会话中运行 `sudoedit "$server_dir/site.nix"`，填入原系统的 `system.stateVersion`，并保留原有引导器、网络、SSH 端口和云平台设置。供应商配置若单独存为同目录的 `provider.nix`，在 `imports` 中加入 `./provider.nix`。[服务器配置示例](../../hosts/servers/site.example.nix)

## 验证 SSH 并启用配置

确认云平台安全组已放行主机的 SSH 端口。保留当前 SSH 会话，先临时启用新配置。

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nix shell 'github:NixOS/nixpkgs/nixos-26.11#git' --command \
  nixos-rebuild test --impure --flake "/etc/nixos#$server_name"
```

在工作站另开终端，用对应的私钥新建连接。将 `VPS` 换成服务器地址，自定义 SSH 端口可用 `-p` 指定。

```bash
ssh -S none -o IdentitiesOnly=yes -i /path/to/admin root@VPS
```

新连接登录成功后，回到原会话，将刚测试的配置设为下次启动项并重启。

```bash
sudo nixos-rebuild boot --impure --flake "/etc/nixos#$server_name" && sudo reboot
```

重启后再用同一把密钥登录。日常更新见[更新与回退](../../README.md#更新与回退)。
