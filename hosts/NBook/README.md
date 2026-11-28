# 从安装介质安装 NBook 配置

本指南从 NixOS 安装介质直接部署 flake 中的 `NBook` 主机。流程会清除选定磁盘上的全部分区和数据，不保留原有系统。

NBook 配置使用 UEFI、2 GiB EFI 分区、LUKS2、Btrfs 的 `@` 与 `@home` 子卷，以及 Lanzaboote。开始前准备：

- 官方 x86_64 Graphical ISO 和有线或无线网络。
- 外接备份盘，内含 `Projects/nixos-config`、需要保留的项目源码和个人数据。
- 当前设备使用的 Secure Boot 签名目录 `/var/lib/sbctl`。此配置从该路径读取 Lanzaboote 密钥；备份与固件中已登记密钥匹配的目录。

不要把唯一备份放在即将重装的磁盘上。若没有备份 Secure Boot 密钥，先暂停清盘，确认如何为设备重新生成并登记密钥。

## 启动安装介质

从 UEFI 启动 NixOS 安装介质并连接网络。若固件拒绝启动介质，可暂时关闭 Secure Boot；安装后先检查启动文件签名，再决定是否重新开启。

用下列命令辨认目标磁盘。按型号、容量和序列号确认内部磁盘，并确保外接备份盘不是目标：

```bash
lsblk -o NAME,PATH,SIZE,MODEL,SERIAL,TRAN,MOUNTPOINTS
ls -l /dev/disk/by-id
```

在桌面环境中挂载外接备份盘，将 `backup_root` 改为实际挂载路径：

```bash
backup_root=/run/media/nixos/BACKUP
test -d "$backup_root/Projects/nixos-config"
test -d "$backup_root/sbctl"
```

## 分区与加密

将 `TARGET-DISK-ID` 替换成上一步确认的整盘 ID。下一个命令会清除该磁盘的分区表：

```bash
disk=/dev/disk/by-id/TARGET-DISK-ID
sudo cfdisk --zero "$disk"
```

在 cfdisk 中选 GPT，创建 2 GiB 的 EFI System 分区，再将剩余空间建为 Linux filesystem 分区。确认分区编号后继续：

```bash
esp=/dev/disk/by-id/TARGET-DISK-ID-part1
luks=/dev/disk/by-id/TARGET-DISK-ID-part2

sudo mkfs.fat -F 32 "$esp"
sudo cryptsetup luksFormat --type luks2 "$luks"
sudo cryptsetup luksHeaderBackup "$luks" --header-backup-file "$backup_root/nbook-luks-header.img"
sudo cryptsetup open "$luks" nbook-root
sudo mkfs.btrfs -f /dev/mapper/nbook-root

sudo mount /dev/mapper/nbook-root /mnt
sudo btrfs subvolume create /mnt/@
sudo btrfs subvolume create /mnt/@home
sudo umount /mnt

sudo mount -o subvol=@,compress=zstd:3 /dev/mapper/nbook-root /mnt
sudo mkdir -p /mnt/home /mnt/boot
sudo mount -o subvol=@home,compress=zstd:3 /dev/mapper/nbook-root /mnt/home
sudo mount -o umask=0077 "$esp" /mnt/boot
```

LUKS header 备份只用于修复损坏的加密头，不能代替解锁口令；将它与备份盘分开妥善保存。

## 准备 flake 并安装

将备份中的配置复制到新系统根目录：

```bash
sudo install -d /mnt/etc/nixos
sudo cp -a "$backup_root/Projects/nixos-config/." /mnt/etc/nixos/
```

生成本机硬件配置，并写入加密分区与 EFI 分区的 UUID：

```bash
luks_uuid=$(sudo cryptsetup luksUUID "$luks")
esp_uuid=$(sudo blkid -s UUID -o value "$esp")
nbook=/mnt/etc/nixos/hosts/NBook

sudo nixos-generate-config --root /mnt --no-filesystems --show-hardware-config \
  | sudo tee "$nbook/hardware-configuration.nix" >/dev/null

sudo tee "$nbook/site.nix" >/dev/null <<EOF
{
  imports = [ ./hardware-configuration.nix ];
  boot.initrd.luks.devices.nbook-root.device = "/dev/disk/by-uuid/$luks_uuid";
  fileSystems."/boot".device = "/dev/disk/by-uuid/$esp_uuid";
}
EOF
```

恢复与设备固件中已登记密钥匹配的备份。保留目录权限：

```bash
sudo install -d -m 0700 /mnt/var/lib/sbctl
sudo cp -a "$backup_root/sbctl/." /mnt/var/lib/sbctl/
sudo chown -R root:root /mnt/var/lib/sbctl
sudo chmod 0700 /mnt/var/lib/sbctl
```

构建并安装 `NBook` 输出。该 flake 已锁定 NixOS 与 Home Manager 版本，安装介质中的 Nix 需要启用 flakes：

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nixos-install --flake 'path:/mnt/etc/nixos#NBook' --no-channel-copy --no-root-password
sudo nixos-enter --root /mnt -c 'passwd noctiro'
```

拔掉安装介质和备份盘，从内部磁盘启动。LUKS 解锁后使用刚设置的密码登录。

## 首次启动与后续更新

检查系统代次、Secure Boot 和签名：

```bash
sudo nixos-rebuild list-generations
sudo bootctl status
sudo sbctl status
sudo sbctl verify
```

确认签名和固件登记密钥匹配后，再在固件设置中开启 Secure Boot。桌面环境、用户工具和 Home Manager 会由 NBook 配置启用；个人数据恢复步骤见[首次启动与个人环境](../../docs/personal.md)。

配置位于 `/etc/nixos`。更改后先测试，再设为当前系统：

```bash
sudo nixos-rebuild test --flake 'path:/etc/nixos#NBook'
sudo nixos-rebuild switch --flake 'path:/etc/nixos#NBook'
```

系统升级保留旧代次。启动失败时，在 systemd-boot 菜单选上一可用代次；需要从运行中的系统回退时使用 `sudo nixos-rebuild switch --rollback`。
