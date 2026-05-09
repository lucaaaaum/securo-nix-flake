self:
{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.services.securo.frontend;
  frontend = pkgs.callPackage ../packages/frontend.nix { };
  description = "Securo - self-hosted personal finance manager";
in
{
  options.services.securo.frontend = {
    enable = mkEnableOption description;

    port = mkOption {
      type = types.port;
      default = 3000;
      description = "Port to run the frontend on.";
    };
  };

  config = mkIf cfg.enable {
    services.nginx = {
      enable = true;
      virtualHosts.securo = {
        listen = [
          {
            addr = "0.0.0.0";
            port = cfg.port;
          }
        ];
        locations."/" = {
          root = frontend;
          tryFiles = [
            "$uri"
            "$uri/"
            "/index.html"
          ];
        };
      };
    };
  };
}
