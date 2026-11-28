{ pkgs, lib, ... }:

let
  # Enter the real loaded profile in-process, so a failed exec or Unix mode
  # bits cannot be mistaken for an AppArmor file denial.
  probe = pkgs.writeText "check-timesyncd-access.py" ''
    import ctypes
    import errno
    import os
    from pathlib import Path

    fixture = Path("/tmp/security-check")
    assert fixture.read_bytes() == b"probe"
    aa = ctypes.CDLL("${lib.getLib pkgs.libapparmor}/lib/libapparmor.so.1", use_errno=True)
    if aa.aa_change_profile(b"systemd-timesyncd") != 0:
        raise OSError(ctypes.get_errno(), "aa_change_profile")
    with open("/etc/machine-id", "rb") as f:
        assert f.read().strip()
    try:
        os.open(fixture, os.O_RDONLY)
    except PermissionError as exc:
        assert exc.errno == errno.EACCES
    else:
        raise AssertionError("timesyncd could read an unrelated file")
  '';
in
{
  name = "server-security";

  nodes.server = { lib, ... }: {
    imports = [ ../profiles/server.nix ];
    system.stateVersion = "26.05";
    services.openssh.ports = [ 2222 ];
    # The QEMU test framework normally disables network time in guests.
    services.timesyncd.enable = lib.mkForce true;
    services.timesyncd.servers = [ "client" ];
    services.timesyncd.fallbackServers = [ ];
  };

  nodes.client = {
    services.chrony = {
      enable = true;
      servers = [ ];
      extraConfig = ''
        local stratum 8
        allow
      '';
    };
    networking.firewall.allowedUDPPorts = [ 123 ];
  };

  testScript = ''
    import shlex

    start_all()
    server.wait_for_unit("multi-user.target")
    client.wait_for_unit("chronyd.service")
    with subtest("running time client is confined and synchronizes with a local peer"):
        server.wait_for_unit("apparmor.service")
        server.wait_for_unit("systemd-timesyncd.service")
        server.succeed("pid=$(systemctl show -p MainPID --value systemd-timesyncd); "
                       "grep -Fx 'systemd-timesyncd (enforce)' /proc/$pid/attr/current")
        server.wait_until_succeeds("test -e /run/systemd/timesync/synchronized", timeout=120)
        server.succeed("printf probe > /tmp/security-check; chmod 644 /tmp/security-check")
        server.succeed("${lib.getExe pkgs.python3} ${probe}")

    with subtest("only public-key SSH succeeds on the configured port"):
        server.wait_for_unit("sshd.service")
        server.wait_for_unit("fail2ban.service")
        server.wait_until_succeeds("fail2ban-client status sshd")
        client.succeed("ssh-keygen -q -t ed25519 -N \"\" -f /tmp/admin")
        pubkey = shlex.quote(client.succeed("cat /tmp/admin.pub").strip())
        server.succeed(f"install -d -m 700 /root/.ssh; echo {pubkey} >> /root/.ssh/authorized_keys; "
                       "chmod 600 /root/.ssh/authorized_keys")
        ssh = "ssh -4 -o BatchMode=yes -o ConnectTimeout=3 -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
        login = f"{ssh} -i /tmp/admin -p 2222 root@server true"
        client.succeed(login)
        client.fail(f"{ssh} -o PubkeyAuthentication=no -p 2222 root@server true")
        client.fail(f"{ssh} -i /tmp/admin -p 22 root@server true")
        server.succeed("sshd -T | grep -Fx 'authenticationmethods publickey'")

    with subtest("the SSH jail blocks and unblocks the client on the custom port"):
        addr = server.succeed("getent ahostsv4 client | awk 'NR == 1 {print $1}'").strip()
        server.succeed(f"fail2ban-client set sshd banip {addr}")
        client.wait_until_fails(login)
        server.succeed(f"fail2ban-client set sshd unbanip {addr}")
        client.wait_until_succeeds(login)
  '';
}
