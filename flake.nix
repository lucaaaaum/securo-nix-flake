{
  description = "Securo - self-hosted personal finance manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        src = pkgs.fetchFromGitHub {
          owner = "securo-finance";
          repo = "securo";
          rev = "v0.11.0";
          hash = "sha256-/PXxNUHlkdH/lBcv9/XyxQ9oD7HpylNA9fzQmmUlEd4=";
        };
      in
      {
        packages.frontend = pkgs.callPackage ./packages/frontend.nix { source = src; };
        packages.backend = pkgs.callPackage ./packages/backend.nix { source = src; };
      }
    )
    // {
      nixosModules.backend = import ./modules/backend.nix self;
      nixosModules.frontend = import ./modules/frontend.nix self;
      nixosModules.default = import ./modules/default.nix self;
    };
}
