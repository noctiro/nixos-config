{ pkgs, pyproject-nix, uv2nix, pyproject-build-systems }:

let
  inherit (pkgs) lib;

  mkToolEnv = { name, workspaceRoot, python, overrides ? (_final: _prev: { }) }:
    let
      workspace = uv2nix.lib.workspace.loadWorkspace { inherit workspaceRoot; };
      pythonSet = (pkgs.callPackage pyproject-nix.build.packages { inherit python; }).overrideScope (
        lib.composeManyExtensions [
          pyproject-build-systems.overlays.wheel
          (workspace.mkPyprojectOverlay { sourcePreference = "wheel"; })
          overrides
        ]
      );
    in
    pythonSet.mkVirtualEnv "${name}-env" workspace.deps.default;
in
lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
  remove-ai-watermarks = import ./remove-ai-watermarks { inherit pkgs mkToolEnv; };
}
