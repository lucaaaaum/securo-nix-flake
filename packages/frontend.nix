{ source, pkgs, ... }:
pkgs.buildNpmPackage {
  pname = "securo-frontend";
  version = "0.11.0";
  src = source;
  sourceRoot = "source/frontend";
  npmDepsHash = "sha256-RfsykB/pk7w55xYjZS+v9VrGJB9YfuEIjG9VzqFS0Ks=";
  installPhase = "cp -r dist $out";
}
