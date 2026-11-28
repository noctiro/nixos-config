{ cider-2, lib }:

cider-2.overrideAttrs (old: {
  # Keep Chromium's sandbox when launching from the terminal or GNOME.
  installPhase = lib.replaceString
    ''--add-flags "--no-sandbox --disable-gpu-sandbox"''
    "" old.installPhase;
  postFixup = old.postFixup + ''
    if grep -Eq -- '--(no-sandbox|disable-gpu-sandbox)' "$out/bin/cider-2"; then
      echo "Cider's launcher disables the Chromium sandbox" >&2
      exit 1
    fi
    ln -s cider-2 "$out/bin/cider"
  '';
})
