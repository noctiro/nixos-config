{ lib, osConfig, ... }:

let
  javaHomeVariables = builtins.filter (name: builtins.match "JAVA[0-9]+_HOME" name != null)
    (builtins.attrNames osConfig.environment.sessionVariables);
in
{
  programs.gradle = {
    enable = true;
    package = null;
    settings."org.gradle.java.installations.fromEnv" = lib.concatStringsSep "," javaHomeVariables;
  };
}
