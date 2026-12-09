flake := justfile_directory()

[private]
default:
    @{{ just_executable() }} --list --unsorted

[private]
_rebuild action sudo_flag="" host="" args="":
    nixos-rebuild {{ action }}{{ if sudo_flag != "" { " " + sudo_flag } else { "" } }} --impure --flake "{{ flake }}{{ if host == "" { "" } else if host =~ '^-' { "" } else { "#" + host } }}"{{ if host =~ '^-' { " " + host } else { "" } }}{{ if args != "" { " " + args } else { "" } }}

# 检查 flake 求值与配置
check *args:
    nix flake check --impure "{{ flake }}"{{ if args != "" { " " + args } else { "" } }}

# 构建配置但不激活（默认当前主机）
build host="" *args: (_rebuild "build" "" host args)

# 临时激活配置，重启后失效（默认当前主机）
test host="" *args: (_rebuild "test" "--sudo" host args)

# 构建并设为下次启动项，不立即切换（默认当前主机）
boot host="" *args: (_rebuild "boot" "--sudo" host args)

# 构建并立即切换系统配置（默认当前主机）
switch host="" *args: (_rebuild "switch" "--sudo" host args)

# 更新 flake.lock（不传参数则更新全部输入）
update *inputs:
    nix flake update --flake "{{ flake }}"{{ if inputs != "" { " " + inputs } else { "" } }}
