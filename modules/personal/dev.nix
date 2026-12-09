{ config, lib, pkgs, extraPackages ? { }, ... }:

let
  toolchain = import ../../lib/toolchain.nix { inherit pkgs; };
  fonts = config.fleet.fonts.primary;
  jdks = map toolchain.zulu.forMajor config.fleet.development.zuluVersions;
  jdkEtcPath = jdk: "jvm/zulu-${toString jdk.major}";
  javaHomes = builtins.listToAttrs (map (jdk:
    lib.nameValuePair jdk.homeVariable "/etc/${jdkEtcPath jdk}"
  ) jdks);

  fnmBin = lib.getExe pkgs.fnm;
  uvPlugin = pkgs.fetchFromGitHub {
    owner = "matthiasha";
    repo = "zsh-uv-env";
    rev = "6a4b901d9874f4c8bd745bba04ebbe4dd6d1a202";
    hash = "sha256-9TCoGjC8mMJLYSEIcOTW1v/KlxH26MvhgVkXSD2vuJY=";
  };
in
{
  imports = [ ./fleet.nix ];

  options.fleet.development = {
    zuluVersions = lib.mkOption {
      type = lib.types.nonEmptyListOf lib.types.ints.positive;
      default = toolchain.zulu.defaultVersions;
      apply = lib.unique;
      description = "Zulu JDK major versions in preference order. The first is the default Java toolchain.";
    };

    zuluPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = map (jdk: jdk.package) jdks;
      internal = true;
      readOnly = true;
      description = "JDK packages for the configured Zulu versions.";
    };
  };

  config = {
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
    programs.nix-ld.enable = true;
    programs.git.config.init.defaultBranch = lib.mkDefault "main";

    programs.java = {
      enable = true;
      package = lib.mkDefault (builtins.head jdks).package;
    };

    # Core toolchains, build tools, and language runtimes.
    environment.systemPackages = with pkgs; toolchain.buildTools ++ [
      android-tools
      bun
      cmake
      flutter
      fnm
      gnumake
      ninja
      nodejs_26
      openssh
      perl
      pkg-config
      (pnpm.override { nodejs-slim = nodejs-slim_26; })
      protobuf
      python3
      rustup
      uv
      wrangler
      zig
    ] ++ toolchain.javaPackagesFor config.programs.java.package;

    # Standalone developer apps and CLI tools (individually toggleable via fleet.apps).
    fleet.apps = {
      zed = {
        package = lib.mkDefault pkgs.zed-editor;
        shortcut.command = lib.mkIf (config.fleet.apps.zed.package == null) (lib.mkDefault "zeditor");
      };
    } // lib.mapAttrs (_: package: { package = lib.mkDefault package; }) (
      {
        inherit (pkgs) antigravity-ide gh nixd;
      }
      // lib.optionalAttrs (extraPackages ? cc-switch) { inherit (extraPackages) cc-switch; }
      // lib.optionalAttrs (extraPackages ? codex) { inherit (extraPackages) codex; }
    );

    environment.etc = builtins.listToAttrs (map (jdk:
      lib.nameValuePair (jdkEtcPath jdk) { source = jdk.package.home; }
    ) jdks);

    environment.sessionVariables = javaHomes // {
      UV_PYTHON_PREFERENCE = "system";
    };

    fleet.userFiles.files = {
      "gradle.properties" = {
        target = "%h/.gradle/gradle.properties";
        source = (pkgs.formats.javaProperties { }).generate "gradle.properties" {
          "org.gradle.java.installations.fromEnv" = lib.concatStringsSep "," (builtins.attrNames javaHomes);
        };
      };
      "zed-settings.json" = lib.mkIf config.fleet.apps.zed.enable {
        target = "%h/.config/zed/global_settings.json";
        source = (pkgs.formats.json { }).generate "zed-settings.json" {
          ui_font_family = fonts.sans;
          ui_font_size = 16;
          buffer_font_family = fonts.mono;
          buffer_font_size = 15;
          terminal.font_family = fonts.mono;
        };
      };
    };

    programs.zsh = lib.mkIf config.programs.zsh.enable {
      shellInit = ''
        export PNPM_HOME="''${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
        typeset -U path
        path+=( "$HOME/.cargo/bin" "$HOME/.bun/bin" "$PNPM_HOME" )
      '';
      interactiveShellInit = ''
        source ${uvPlugin}/zsh-uv-env.plugin.zsh
        eval "$(XDG_DATA_HOME="''${XDG_DATA_HOME:-$HOME/.local/share}" ${fnmBin} env --use-on-cd --shell zsh)"
        if [[ -n "$FNM_DIR" && ! -e "$FNM_DIR/aliases/default" && ! -L "$FNM_DIR/aliases/default" ]]; then
          ${fnmBin} default system
        fi
      '';
    };
  };
}
