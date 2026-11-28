{ config, lib, pkgs, ... }:

let
  javaHomeVariables = builtins.filter (name: builtins.match "JAVA[0-9]+_HOME" name != null)
    (builtins.attrNames config.environment.sessionVariables);
in
{
  imports = [ ../user-files.nix ];

  fleet.userFiles.files."gradle.properties" = {
    target = "%h/.gradle/gradle.properties";
    source = (pkgs.formats.javaProperties { }).generate "gradle.properties" {
      "org.gradle.java.installations.fromEnv" = lib.concatStringsSep "," javaHomeVariables;
    };
  };
}
