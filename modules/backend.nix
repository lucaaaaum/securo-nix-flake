self:
{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.services.securo.backend;
  backend = self.packages.${pkgs.system}.backend;
  description = "Securo - self-hosted personal finance manager";
in
{
  options.services.securo.backend = {
    enable = mkEnableOption description;

    port = mkOption {
      type = types.port;
      default = 3000;
      description = "Port to run the backend on.";
    };

    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/securo";
      description = "Directory to store application data.";
    };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Path to a file containing environment variables for the backend.";
    };

    database = mkOption {
      type = types.submodule {
        options = {
          url = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Database connection URL.";
          };
        };
      };
      default = { };
    };

    redis = mkOption {
      type = types.submodule {
        options = {
          url = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Redis connection URL.";
          };
        };
      };
      default = { };
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the firewall for the backend port.";
    };
  };

  config = mkIf cfg.enable {
    systemd.services.securo-backend = {
      inherit description;
      wantedBy = [ "multi-user.target" ];
      after = [
        "network.target"
        "postgresql.service"
        "redis.service"
      ];

      environment = {
        REDIS_URL = cfg.redis.url;
        DATA_DIR = cfg.dataDir;
      }
      // optionalAttrs (cfg.database.url != null) {
        DATABASE_URL = cfg.database.url;
      };

      serviceConfig = {
        ExecStartPre = "${backend}/bin/securo-migrate";
        ExecStart = "${backend}/bin/securo-api --port ${toString cfg.port}";
        EnvironmentFile = mkIf (cfg.environmentFile != null) cfg.environmentFile;
        DynamicUser = true;
        StateDirectory = "securo";
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [ cfg.port ];
  };
}
