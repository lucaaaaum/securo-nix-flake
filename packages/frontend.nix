{ source, pkgs, ... }:
pkgs.buildNpmPackage {
  pname = "securo-frontend";
  version = "0.10.3";
  src = source;
  sourceRoot = "source/frontend";
  npmDepsHash = "sha256-VbJI1WsEJB3xPZUAuERMM9IeEIdFzGpWox3OAWbPJ28=";
  installPhase = "cp -r dist $out";
}
