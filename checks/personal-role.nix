{ pkgs, lib, personal }:

let
  desktop = lib.nixosSystem {
    modules = [
      personal
      {
        nixpkgs.hostPlatform = pkgs.stdenv.hostPlatform.system;
        system.stateVersion = "26.05";
      }
    ];
  };
  otherHost = desktop.extendModules {
    modules = [ {
      fleet.personal.user = "desktop-user";
      users.groups.editors = { };
      users.users.desktop-user.group = "editors";
      fleet.apps.kitty.enable = false;
      fleet.development.zuluVersions = [ 17 ];
      environment.sessionVariables.JAVA21_HOME = "/opt/other-jdk";
      services.xserver.xkb = { layout = "fr,us,de"; variant = ",intl"; };
    } ];
  };
  cfg = otherHost.config;
  user = cfg.users.users.desktop-user;
  inputSources = lib.concatMap (db: db.settings."org/gnome/desktop/input-sources".sources or [ ])
    cfg.programs.dconf.profiles.user.databases;
in
assert lib.filterAttrs (_: account: account.isNormalUser) desktop.config.users.users == { };
assert desktop.config.fleet.userFiles.user == null;
assert user.isNormalUser && user.uid == null && user.group == "editors";
assert !(lib.elem "wheel" user.extraGroups);
assert cfg.fleet.userFiles.user == "desktop-user";
assert cfg.environment.etc ? "nixos-personal/zed-settings.json";
assert !(cfg.environment.etc ? "nixos-personal/kitty.conf");
assert map toString inputSources == map (source: toString (lib.gvariant.mkTuple source)) [
  [ "xkb" "fr" ] [ "xkb" "us+intl" ] [ "xkb" "de" ] [ "ibus" "rime" ]
];
assert cfg.fleet.apps.prismlauncher.package.drvPath
  == (otherHost.pkgs.prismlauncher.override { jdks = [ otherHost.pkgs.zulu17 ]; }).drvPath;
pkgs.runCommandLocal "personal-role" { } ''
  grep -Eq '^org\.gradle\.java\.installations\.fromEnv[[:space:]]*=[[:space:]]*JAVA17_HOME$' \
    ${cfg.fleet.userFiles.files."gradle.properties".source}
  touch "$out"
''
