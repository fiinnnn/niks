{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.loki;
in {
  options.${namespace}.services.loki = with types; {
    enable = mkBoolOpt false "Enable Loki";
    port = mkOpt int 3030 "Port for Loki";
    enablePromtail = mkBoolOpt true "Enable Promtail agent";
    promtailPort = mkOpt int 3031 "Port for Promtail";
  };

  config = mkIf cfg.enable {
    services.loki = {
      enable = true;
      configuration = {
        server.http_listen_port = cfg.port;
        auth_enabled = false;

        ingester = {
          lifecycler = {
            address = "localhost";
            ring = {
              kvstore = {
                store = "inmemory";
              };
              replication_factor = 1;
            };
          };
          chunk_idle_period = "1h";
          max_chunk_age = "1h";
          chunk_target_size = 999999;
          chunk_retain_period = "30s";
        };

        limits_config = {
          ingestion_rate_mb = 16;
          ingestion_burst_size_mb = 32;
        };

        schema_config = {
          configs = [
            {
              from = "2024-06-09";
              store = "tsdb";
              object_store = "filesystem";
              schema = "v13";
              index = {
                prefix = "index_";
                period = "24h";
              };
            }
          ];
        };

        storage_config = {
          tsdb_shipper = {
            active_index_directory = "/var/lib/loki/tsdb-shipper-active";
            cache_location = "/var/lib/loki/tsdb-shipper-cache";
            cache_ttl = "24h";
          };

          filesystem = {
            directory = "/var/lib/loki/chunks";
          };
        };

        limits_config = {
          reject_old_samples = true;
          reject_old_samples_max_age = "168h";
        };

        table_manager = {
          retention_deletes_enabled = false;
          retention_period = "0s";
        };

        compactor = {
          working_directory = "/var/lib/loki";
          compactor_ring = {
            kvstore = {
              store = "inmemory";
            };
          };
        };
      };
    };

    services.promtail = mkIf cfg.enablePromtail {
      enable = true;
      configuration = {
        server = {
          http_listen_port = cfg.promtailPort;
          grpc_listen_port = 0;
        };
        positions = {
          filename = "/tmp/positions.yaml";
        };
        clients = [
          {
            url = "http://localhost:${toString cfg.port}/loki/api/v1/push";
          }
        ];
        scrape_configs = [
          {
            job_name = "journal";
            journal = {
              max_age = "12h";
              labels = {
                job = "systemd-journal";
                host = "${config.networking.hostName}";
              };
            };
            relabel_configs = [
              {
                source_labels = ["__journal__systemd_unit"];
                target_label = "unit";
              }
            ];
          }
        ];
      };
    };

    services.grafana.provision.datasources.settings = mkIf config.${namespace}.services.grafana.enable {
      deleteDatasources = [
        {
          name = "Loki";
          orgId = 1;
        }
      ];
      datasources = [
        {
          name = "Loki";
          type = "loki";
          access = "proxy";
          url = "http://localhost:${toString cfg.port}";
        }
      ];
    };

    environment.persist.directories = [
      "/var/lib/loki"
    ];
  };
}
