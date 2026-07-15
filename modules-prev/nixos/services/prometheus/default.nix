{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.prometheus;
in {
  options.${namespace}.services.prometheus = with types; {
    enable = mkBoolOpt false "Enable Prometheus";
    port = mkOpt int 9001 "Port for Prometheus to bind to";
    nodeExporterPort = mkOpt int 9002 "Port for node exporter to bind to";
    scrapeInterval = mkOpt str "5s" "Scrape interval for jobs";
  };

  config = mkIf cfg.enable {
    services.prometheus = {
      enable = true;
      port = cfg.port;
      exporters = {
        node = {
          enable = true;
          enabledCollectors = ["systemd"];
          port = cfg.nodeExporterPort;
        };
      };
      scrapeConfigs = [
        {
          job_name = "node";
          scrape_interval = "${cfg.scrapeInterval}";
          static_configs = [
            {
              targets = ["localhost:${toString cfg.nodeExporterPort}"];
            }
          ];
        }
      ];
    };

    services.grafana.provision.datasources.settings = mkIf config.${namespace}.services.grafana.enable {
      deleteDatasources = [
        {
          name = "Prometheus";
          orgId = 1;
        }
      ];
      datasources = [
        {
          name = "Prometheus";
          type = "prometheus";
          access = "proxy";
          url = "http://0.0.0.0:${toString cfg.port}";
          isDefault = true;
          jsonData = {
            scrapeInterval = "${cfg.scrapeInterval}";
          };
        }
      ];
    };

    environment.persist.directories = [
      "/var/lib/prometheus2"
    ];
  };
}
