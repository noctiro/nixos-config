{ pkgs, mkToolEnv }:

let
  name = "remove-ai-watermarks";
  python = pkgs.python314;
  searchPythonLibraries = packages: pkgs.lib.concatMapStringsSep "\n"
    (package: ''addAutoPatchelfSearchPath "${package}/${python.sitePackages}"'')
    packages;
  env = mkToolEnv {
    inherit name python;
    workspaceRoot = ./.;
    overrides = final: prev: {
      nvidia-cufile = prev.nvidia-cufile.overrideAttrs (old: {
        buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.rdma-core ];
      });
      nvidia-cusolver = prev.nvidia-cusolver.overrideAttrs (old: {
        preFixup = (old.preFixup or "") + "\n" + searchPythonLibraries (with final; [
          nvidia-cublas
          nvidia-cusparse
          nvidia-nvjitlink
        ]);
      });
      nvidia-nvshmem-cu13 = prev.nvidia-nvshmem-cu13.overrideAttrs (old: {
        buildInputs = (old.buildInputs or [ ]) ++ (with pkgs; [
          libfabric
          openmpi
          pmix
          rdma-core
          ucx
        ]);
      });
      torch = prev.torch.overrideAttrs (old: {
        # The NVIDIA kernel driver supplies libcuda at runtime.
        autoPatchelfIgnoreMissingDeps = [ "libcuda.so.1" ];
        preFixup = (old.preFixup or "") + "\n" + searchPythonLibraries (with final; [
          nvidia-cublas
          nvidia-cuda-cupti
          nvidia-cuda-nvrtc
          nvidia-cuda-runtime
          nvidia-cudnn-cu13
          nvidia-cufft
          nvidia-cufile
          nvidia-cusolver
          nvidia-cusparse
          nvidia-cusparselt-cu13
          nvidia-nccl-cu13
          nvidia-nvshmem-cu13
        ]);
      });
      torchvision = prev.torchvision.overrideAttrs (old: {
        preFixup = (old.preFixup or "") + "\n" + searchPythonLibraries (with final; [
          nvidia-cuda-runtime
          torch
        ]);
      });
    };
  };
in
pkgs.runCommand name {
  nativeBuildInputs = [ pkgs.makeWrapper ];
  meta.mainProgram = name;
  passthru.pythonEnv = env;
} ''
  makeWrapper ${env}/bin/${name} "$out/bin/${name}" \
    --prefix LD_LIBRARY_PATH : /run/opengl-driver/lib
''
