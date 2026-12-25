{
  inputs,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) system;
  nixvimFlake = inputs.nixvim;

  # The nixvim flake imports its own nixpkgs, so host overlays never reach it.
  # Mirror its package set here in order to patch broken packages.
  nixvimPkgs = import nixvimFlake.inputs.nixpkgs {
    inherit system;
    config.allowUnfree = true;
    overlays = [
      (_final: prev: {
        stable = import nixvimFlake.inputs.nixpkgs-stable {
          inherit system;
          config.allowUnfree = true;
          config.nvidia.acceptLicense = true;
        };

        # The wheel's metadata is named "cmakelang", which fails nixpkgs' python
        # metadata check against pname "cmake-format". Once nixpkgs fixes this,
        # go back to inputs.nixvim.packages.${system}.default.
        cmake-format = prev.cmake-format.overrideAttrs {
          dontCheckPythonMetadata = true;
        };
      })
    ];
  };

  nvim = nixvimFlake.inputs.nixvim.legacyPackages.${system}.makeNixvimWithModule {
    pkgs = nixvimPkgs;
    module = import "${nixvimFlake}/config";
    extraSpecialArgs.pkgs = nixvimPkgs;
  };
in {
  home-manager.sharedModules = [
    (_: {
      home.packages = [nvim];
    })
  ];
}
