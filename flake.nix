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
          rev = "v0.10.3";
          hash = "sha256-3cHB5YRIC4q8FIPucpnbqDK7woZ6BhHOVQiWnGmNKrs=";
        };
      in
      {
        packages.frontend = pkgs.callPackage ./packages/frontend.nix { source = src; };
        packages.backend = pkgs.callPackage ./packages/backend.nix { source = src; };
      }
    )
    // {
      nixosModules.securo-backend = import ./modules/backend.nix self;
      nixosModules.securo-frontend = import ./modules/frontend.nix self;
      nixosModules.securo = import ./modules/securo.nix self;
    };
}
