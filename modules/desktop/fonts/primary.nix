{ config, lib, ... }:

let
  defaults = config.fonts.fontconfig.defaultFonts;
in
{
  options.fleet.desktop.primaryFonts = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    internal = true;
    readOnly = true;
    default = {
      sans = builtins.head (defaults.sansSerif ++ [ "sans-serif" ]);
      mono = builtins.head (defaults.monospace ++ [ "monospace" ]);
    };
    description = "Primary font families resolved from the system Fontconfig defaults.";
  };
}
