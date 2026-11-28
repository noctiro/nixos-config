{ config, lib, pkgs, ... }:

let
  defaults = config.fonts.fontconfig.defaultFonts;
  primary = config.fleet.desktop.primaryFonts;
  appleFamilies = [ "SF Pro" "SF Pro Text" "SF Pro Display" primary.sans ];
  alias = family: preferences: ''
    <alias binding="same"><family>${family}</family><prefer>
      ${lib.concatMapStringsSep "\n" (name: "<family>${lib.escapeXML name}</family>") preferences}
    </prefer></alias>
  '';
  regionalRules = lang: region:
    lib.concatMapStringsSep "\n" (style: ''
      <match target="pattern">
        <test name="family" compare="eq"><string>${style.generic}</string></test>
        <test name="lang" compare="contains"><string>${lang}</string></test>
        <edit name="family" mode="prepend" binding="strong"><string>${style.family} ${region}</string></edit>
      </match>
    '') [
      { generic = "sans-serif"; family = "Noto Sans CJK"; }
      { generic = "serif"; family = "Noto Serif CJK"; }
    ];
in
{
  imports = [ ./primary.nix ];

  nixpkgs.config.allowUnfreePackages = [ "misans-desktop" ];
  fonts = {
    # The NixOS set includes Noto CJK Sans, Serif and Color Emoji.
    enableDefaultPackages = true;
    packages = with pkgs; [
      (callPackage ../../../packages/misans-desktop.nix { })
      maple-mono.NF-CN-unhinted
    ];
    fontconfig = {
      defaultFonts = {
        sansSerif = lib.mkDefault ([ "MiSans VF" "MiSans L3" ] ++ defaults.emoji ++ [ "Noto Sans CJK SC" ]);
        serif = lib.mkDefault ([ "Noto Serif CJK SC" ] ++ defaults.emoji);
        monospace = lib.mkDefault ([ "Maple Mono NF CN" ] ++ defaults.emoji ++ [ "Noto Sans Mono CJK SC" ]);
        emoji = lib.mkDefault [ "Apple Color Emoji" "Noto Color Emoji" ];
      };
      antialias = true;
      hinting.style = "slight";
      localConf = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          ${alias "system-ui" (lib.unique [ primary.sans "sans-serif" ])}
          ${alias "-apple-system" appleFamilies}
          ${alias "BlinkMacSystemFont" appleFamilies}
          ${regionalRules "zh-tw" "TC"}
          ${regionalRules "zh-hk" "HK"}
          ${regionalRules "ja" "JP"}
          ${regionalRules "ko" "KR"}
        </fontconfig>
      '';
    };
  };
}
