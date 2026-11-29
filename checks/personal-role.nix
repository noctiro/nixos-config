{ pkgs, lib, personal, desktop }:

let
  systemWith = module: lib.nixosSystem {
    modules = [
      module
      {
        nixpkgs.hostPlatform = pkgs.stdenv.hostPlatform.system;
        system.stateVersion = "26.05";
      }
    ];
  };
  baseDesktop = (systemWith ../nixos/desktop).config;
  desktopPreset = (systemWith desktop).config;
  personalHost = systemWith personal;
  owner = (personalHost.extendModules {
    modules = [
      ../hosts/personal/noctiro.nix
      { fleet.hermes.settings.agent.max_turns = 40; }
    ];
  }).config;
  otherHost = personalHost.extendModules {
    modules = [ {
      fleet.personal.user = "desktop-user";
      users.groups.editors = { };
      users.users.desktop-user.group = "editors";
      fleet.apps.kitty.enable = false;
      fleet.apps.librewolf.enable = false;
      fleet.hermes.settings.webapp.enabled = true;
      fleet.gnome.extensions = lib.mkForce [ ];
      fleet.development.zuluVersions = [ 17 ];
      environment.sessionVariables.JAVA21_HOME = "/opt/other-jdk";
      services.xserver.xkb = { layout = "fr,us,de"; variant = ",intl"; };
    } ];
  };
  cfg = otherHost.config;
  withoutHermes = otherHost.extendModules {
    modules = [ { fleet.apps.hermes-agent.enable = false; } ];
  };
  user = cfg.users.users.desktop-user;
  inputSources = lib.concatMap (db: db.settings."org/gnome/desktop/input-sources".sources or [ ])
    cfg.programs.dconf.profiles.user.databases;
in
assert baseDesktop.fleet.apps.nautilus.enable && !(baseDesktop.fleet.apps ? kitty);
assert desktopPreset.fleet.apps.kitty.enable && desktopPreset.fleet.apps.kitty.shortcut.binding == "<Super>t";
assert personalHost.config.fleet.apps.kitty.enable;
assert lib.filterAttrs (_: account: account.isNormalUser) personalHost.config.users.users == { };
assert !personalHost.config.services.bootvine.enable;
assert owner.fleet.personal.user == "noctiro" && owner.services.bootvine.enable;
assert owner.fleet.hermes.settings.agent.max_turns == 40;
assert !owner.fleet.hermes.computerUse.enable && !owner.fleet.hermes.sandboxes.enable;
assert personalHost.config.fleet.userFiles.user == null;
assert !(personalHost.config.environment.etc ? "hermes/config.yaml");
assert personalHost.config.xdg.mime.defaultApplications."x-scheme-handler/https" == "librewolf.desktop";
assert personalHost.config.fleet.apps.chromium.enable && personalHost.config.fleet.apps.thunderbird.enable;
assert user.isNormalUser && user.uid == null && user.group == "editors";
assert !(lib.elem "wheel" user.extraGroups);
assert cfg.fleet.userFiles.user == "desktop-user";
assert cfg.environment.etc ? "nixos-personal/zed-settings.json";
assert !(cfg.environment.etc ? "nixos-personal/kitty.conf");
assert !(cfg.xdg.mime.defaultApplications ? "x-scheme-handler/https");
assert !(cfg.users.users ? hermes-sandboxes) && !(cfg.systemd.sockets ? hermes-sandboxes);
assert cfg.environment.etc ? "hermes/config.yaml";
assert !(withoutHermes.config.environment.etc ? "hermes/config.yaml");
assert !(cfg.systemd.user.services ? hermes-gateway);
assert !(cfg.systemd.user.services ? cua-driver) && !(cfg.environment.etc ? "hermes/.env");
assert lib.any (db: toString (db.settings."org/gnome/shell".enabled-extensions or "")
  == toString (lib.gvariant.mkEmptyArray lib.gvariant.type.string)) cfg.programs.dconf.profiles.user.databases;
assert lib.all (db: !(db.settings or { } ? "org/gnome/shell/extensions/copyous")) cfg.programs.dconf.profiles.user.databases;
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
