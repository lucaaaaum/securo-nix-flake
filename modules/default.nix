self:
{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.services.securo;
  description = "Securo - self-hosted personal finance manager";
in
{
  imports = [
    (import ./backend.nix self)
    (import ./frontend.nix self)
  ];

  options.services.securo = {
    enable = mkEnableOption description;

    port = mkOption {
      type = types.port;
      default = 3000;
      description = "Port to run the frontend on.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the firewall for the frontend port.";
    };
  };

  config = mkIf cfg.enable {
    services.securo.backend.enable = true;
    services.securo.frontend = {
      enable = true;
      port = cfg.port;
    };

    services.nginx = {
      enable = true;
      virtualHosts.securo = {
        locations."/api/" = {
          proxyPass = "http://127.0.0.1:${toString config.services.securo.backend.port}/";
        };
      };
    };

    openFirewall = mkIf cfg.openFirewall {
      services.securo.backend.openFirewall = true;
      networking.firewall.allowedTCPPorts = [ cfg.port ];
    };
  };
}
