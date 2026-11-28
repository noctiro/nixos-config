{ lib, osConfig, ... }:

{
  imports = lib.concatMap
    (app: lib.optional (app.enable && app.home != null) app.home)
    (lib.attrValues osConfig.fleet.apps);
}
