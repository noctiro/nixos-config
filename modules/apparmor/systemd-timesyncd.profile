abi <abi/4.0>,
include <tunables/global>

profile systemd-timesyncd /nix/store/*-systemd-*/lib/systemd/systemd-timesyncd flags=(attach_disconnected) {
  include <abstractions/base>
  include <abstractions/nameservice-strict>

  capability sys_time,
  network inet dgram,
  network inet6 dgram,
  network inet stream,
  network inet6 stream,
  network netlink raw,
  unix,
  dbus bus=system,

  # NixOS links libraries, public configuration and vendor drop-ins into the store.
  # systemd opens parent directories while resolving configuration paths.
  / r,
  /{etc,etc/systemd,run,run/systemd,usr,usr/lib,usr/local,usr/local/lib,nix,nix/store}/ r,
  /nix/store/** r,
  /nix/store/*/lib{,64}/**.so* m,
  /nix/store/*-systemd-*/lib/systemd/systemd-timesyncd m,

  /etc/{adjtime,machine-id} r,
  /etc/systemd/timesyncd.conf r,
  /{etc,run}/systemd/timesyncd.conf.d/{,**} r,
  /proc/*/cgroup r,
  /proc/pressure/* r,
  /run/current-system/systemd/lib/systemd/ r,
  /run/dbus/system_bus_socket rw,
  /run/nscd/socket rw,
  /run/systemd/{notify,resolve/io.systemd.Resolve} rw,
  /run/systemd/netif/{,**} r,
  /run/systemd/timesync/{,**} rw,
  /var/lib/systemd/timesync/ r,
  owner /var/lib/systemd/timesync/clock rw,
}
