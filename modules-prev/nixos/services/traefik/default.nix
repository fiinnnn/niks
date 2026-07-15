{
  config,
  lib,
  namespace,
  domainName,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.traefik;
in {
  options.${namespace}.services.traefik = with types; {
    enable = mkBoolOpt false "Enable traefik";
    openFirewall = mkBoolOpt true "Open port 80 and 443 in the firewall";
    enableMetrics = mkBoolOpt false "Enable Prometheus metrics";
    metricsPort = mkOpt int 8899 "Traefik metrics port";
  };

  config = mkIf cfg.enable {
    services.traefik = {
      enable = true;

      staticConfigOptions = {
        api.dashboard = true;
        accessLog = {
          filePath = "/var/log/traefik/access.log";
          format = "json";
          addInternals = true;
          fields.headers = {
            defaultMode = "drop";
            names = {
              User-Agent = "keep";
            };
          };
        };

        metrics = mkIf cfg.enableMetrics {
          addInternals = true;

          prometheus = {
            addEntryPointsLabels = true;
            addRoutersLabels = true;
            addServicesLabels = true;
            entryPoint = "metrics";
          };
        };

        entryPoints = {
          web = {
            address = ":80";
            http.redirections.entrypoint = {
              to = "websecure";
              scheme = "https";
            };
          };

          websecure = {
            address = ":443";
            http.tls = {};
            asDefault = true;
          };

          metrics = mkIf cfg.enableMetrics {
            address = ":${toString cfg.metricsPort}";
          };
        };
      };

      dynamicConfigOptions = {
        tls = {
          certificates = [
            {
              certFile = "/var/lib/acme/${domainName}/cert.pem";
              keyFile = "/var/lib/acme/${domainName}/key.pem";
            }
          ];
        };

        http = {
          routers.dashboard = {
            rule = "Host(`traefik.${domainName}`)";
            service = "api@internal";
            middlewares = ["auth"];
          };
        };
      };
    };

    systemd.services.traefik.serviceConfig.LogsDirectory = ["traefik"];

    users.users.traefik.extraGroups = ["acme"];

    security.acme.certs."${domainName}".reloadServices = ["traefik.service"];

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [80 443];

    services.logrotate = {
      enable = true;
      settings.traefik = {
        files = "/var/log/traefik/access.log";
        rotate = 14;
        frequency = "daily";
        su = "traefik traefik";
        compress = true;
        delaycompress = true;
        postrotate = ''
          systemctl reload traefik
        '';
      };
    };

    services.prometheus.scrapeConfigs = mkIf (cfg.enableMetrics && config.${namespace}.services.prometheus.enable) [
      {
        job_name = "traefik";
        scrape_interval = "${config.${namespace}.services.prometheus.scrapeInterval}";
        static_configs = [
          {
            targets = ["localhost:${toString cfg.metricsPort}"];
          }
        ];
      }
    ];

    services.promtail.configuration.scrape_configs = mkIf (cfg.enableMetrics && config.${namespace}.services.loki.enablePromtail) [
      {
        job_name = "traefik_access";
        static_configs = [
          {
            targets = ["localhost"];
            labels = {
              job = "traefik_access";
              __path__ = "/var/log/traefik/*.log";
            };
          }
        ];
      }
    ];
  };
}
