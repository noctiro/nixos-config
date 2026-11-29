#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

(( EUID == 0 )) || fail '请用 sudo 运行安装脚本。'
[[ -d /sys/firmware/efi && -f /iso/EFI/nixos-installer-image ]] &&
  findmnt --mountpoint /iso >/dev/null || fail '请从 NixOS Minimal ISO 以 UEFI 模式启动。'
if findmnt --mountpoint /mnt >/dev/null; then
  fail '/mnt 已挂载；未运行 Disko。'
fi

device=$(lsblk -dnpro NAME,TYPE,TRAN,RM,RO |
  awk '$2 == "disk" && $3 == "nvme" && $4 == 0 && $5 == 0 { print $1 }')
[[ -n "$device" && "$device" != *$'\n'* ]] || fail '需要恰好一块可写的非可移除 NVMe 整盘；未运行 Disko。'
mounts=$(lsblk -nro MOUNTPOINTS -- "$device")
[[ -z "${mounts//[[:space:]]/}" ]] || fail '目标盘仍在使用；未运行 Disko。'

shopt -s nullglob
disk=
for link in /dev/disk/by-id/nvme-eui.* /dev/disk/by-id/nvme-uuid.* /dev/disk/by-id/nvme-*; do
  if [[ "$link" =~ ^/dev/disk/by-id/nvme-[a-zA-Z0-9_.:+-]+$ && $(readlink -f -- "$link") == "$device" ]]; then
    disk=$link
    break
  fi
done
[[ -n "$disk" ]] || fail '找不到目标盘的 by-id 路径；未运行 Disko。'

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.."
[[ -d .git ]] || fail '请从克隆的 Git 仓库运行安装脚本。'
scratch=$(mktemp -d /tmp/nbook-install.XXXXXXXX)
trap 'rm -r -- "$scratch"' EXIT
staging=$scratch/source
nix_cmd=(nix --extra-experimental-features 'nix-command flakes')
"${nix_cmd[@]}" flake prefetch . --out-link "$scratch/public"
cp -R -- "$scratch/public/." "$staging"
chmod -R u+w -- "$staging"

nbook_dir=$staging/hosts/personal/NBook
nixos-generate-config --no-filesystems --show-hardware-config > "$nbook_dir/hardware-configuration.nix"
cat > "$nbook_dir/site.nix" <<EOF
{
  imports = [
    ./hardware-configuration.nix
    (import ./disko.nix { device = "$disk"; })
  ];
}
EOF

flake="path:$staging"
nbook_config="$flake#nixosConfigurations.NBook.config"
system_build="$nbook_config.system.build"
login_user=$("${nix_cmd[@]}" eval --no-update-lock-file --raw "$nbook_config.fleet.personal.user")
"${nix_cmd[@]}" eval --no-update-lock-file --raw "$system_build.toplevel.drvPath" >/dev/null
"${nix_cmd[@]}" run --no-update-lock-file "$system_build.destroyFormatMount"
findmnt --mountpoint /mnt >/dev/null &&
  findmnt --mountpoint /mnt/boot >/dev/null || fail '安装目标未挂载；未运行 nixos-install。'

config_dir=/mnt/etc/nixos
install -d -- "$config_dir"
cp -R -- "$staging/." .git "$config_dir/"

"${nix_cmd[@]}" run --no-update-lock-file "$flake#sbctl" -- create-keys
install -d -m 0700 /mnt/var/lib/sbctl
cp -R /var/lib/sbctl/. /mnt/var/lib/sbctl/

nixos-install --flake "$flake#NBook" --no-update-lock-file --no-channel-copy --no-root-passwd
nixos-enter --root /mnt -- passwd -- "$login_user"
reboot
