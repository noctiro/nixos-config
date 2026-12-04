# 将一台 VPS 接入服务器配置

准备一台能登录的 NixOS VPS，并确认能打开云平台控制台。[服务器角色](../../nixos/roles/server.nix)

## 准备配置

在工作站用实际公钥路径和当前 SSH 登录地址上传管理员公钥。

```bash
scp /path/to/admin.pub USER@VPS:admin.pub
```

在 VPS 上运行这段命令，原配置会移到 `/etc/nixos.before-fleet`。`server_name` 默认取短主机名，也可在第一行指定唯一名称。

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

在同一会话中用 `sudoedit "$server_dir/site.nix"` 填入原系统的 `system.stateVersion`，保留原有引导器、网络、SSH 端口和云平台设置。供应商配置若单独放在同目录的 `provider.nix`，在 `imports` 中加 `./provider.nix`。[服务器配置示例](../../hosts/servers/site.example.nix)

## 验证 SSH 并启用配置

确认云平台安全组已放行主机的 SSH 端口。保留当前 SSH 会话，先临时启用新配置。

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nix shell 'github:NixOS/nixpkgs/nixos-26.11#git' --command \
  nixos-rebuild test --impure --flake "/etc/nixos#$server_name"
```

在工作站另开终端，用对应私钥登录。将 `VPS` 换成服务器地址，自定义 SSH 端口用 `-p` 指定。

```bash
ssh -S none -o IdentitiesOnly=yes -i /path/to/admin root@VPS
```

登录成功后，回到原会话，将已测试的配置设为下次启动项并重启。

```bash
sudo nixos-rebuild boot --impure --flake "/etc/nixos#$server_name" && sudo reboot
```

重启后用同一把密钥验证登录。[日常更新与回退](../../README.md#更新与回退)
