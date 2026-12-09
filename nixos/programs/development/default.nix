{ config, lib, pkgs, ... }:

let
  toolchain = import ../../../packages/toolchain.nix { inherit pkgs; };
  jdks = map toolchain.zulu.forMajor config.fleet.development.zuluVersions;
  jdkEtcPath = jdk: "jvm/zulu-${toString jdk.major}";
  javaHomes = builtins.listToAttrs (map (jdk:
    lib.nameValuePair jdk.homeVariable "/etc/${jdkEtcPath jdk}"
  ) jdks);
in
{
  imports = [ ../../users/files.nix ];

  options.fleet.development.zuluVersions = lib.mkOption {
    type = lib.types.nonEmptyListOf lib.types.ints.positive;
    default = toolchain.zulu.defaultVersions;
    apply = lib.unique;
    description = "Zulu JDK major versions in preference order. The first is the default Java toolchain.";
  };

  options.fleet.development.zuluPackages = lib.mkOption {
    type = lib.types.listOf lib.types.package;
    default = map (jdk: jdk.package) jdks;
    internal = true;
    readOnly = true;
    description = "JDK packages for the configured Zulu versions.";
  };

  config = {
    programs.java = {
      enable = true;
      package = lib.mkDefault (builtins.head jdks).package;
    };
    programs.nix-ld.enable = true;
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
    environment.etc = builtins.listToAttrs (map (jdk:
      lib.nameValuePair (jdkEtcPath jdk) { source = jdk.package.home; }
    ) jdks);
    environment.sessionVariables = javaHomes // {
      UV_PYTHON_PREFERENCE = "system";
    };
    fleet.userFiles.files."gradle.properties" = {
      target = "%h/.gradle/gradle.properties";
      source = (pkgs.formats.javaProperties { }).generate "gradle.properties" {
        "org.gradle.java.installations.fromEnv" = lib.concatStringsSep "," (builtins.attrNames javaHomes);
      };
    };
  };
}
