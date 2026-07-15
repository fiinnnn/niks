{
  config,
  lib,
  namespace,
  domainName,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.homepage-dashboard;
in {
  options.${namespace}.services.homepage-dashboard = with types; {
    enable = mkBoolOpt false "Enable homepage-dashboard";
    port = mkOpt int 8082 "Port for Homepage to bind to";
  };

  config = mkIf cfg.enable {
    services.homepage-dashboard = {
      enable = true;
      listenPort = cfg.port;
      settings = {
        title = "${config.networking.hostName} home";
        background = {
          image = "https://images.unsplash.com/photo-1509023464722-18d996393ca8?q=80&w=2070&auto=format&fit=crop";
          opacity = 30;
        };
        cardBlur = "";
        theme = "dark";
        color = "stone";
        hideVersion = true;
        headerStyle = "clean";
        statusStyle = "basic";
        layout = [
          {
            media = {
              style = "row";
              columns = 2;
            };
          }
          {
            services = {};
          }
          {
            system = {};
          }
          {
            monitoring = {};
          }
          {
            tailnet = {
              style = "row";
              columns = 4;
            };
          }
        ];
      };
      widgets = [
        {
          greeting = {
            text = "red-fox";
          };
        }
      ];
      services = [
        {
          media = [
            {
              "Jellyfin" = {
                icon = "jellyfin.svg";
                href = "https://watch.${domainName}";
                siteMonitor = "https://watch.${domainName}";
              };
            }
            {
              "Jellyseerr" = {
                icon = "jellyseerr.svg";
                href = "https://seerr.${domainName}";
                siteMonitor = "https://seerr.${domainName}";
              };
            }
          ];
        }
        {
          services = [
            {
              "Radarr" = {
                icon = "radarr.svg";
                href = "http://red-fox:7878";
              };
            }
            {
              "Sonarr" = {
                icon = "sonarr.svg";
                href = "http://red-fox:8989";
              };
            }
            {
              "Prowlarr" = {
                icon = "prowlarr.svg";
                href = "http://red-fox:9696";
              };
            }
          ];
        }
        {
          system = [
            {
              "Authelia" = {
                icon = "authelia.svg";
                href = "https://auth.${domainName}";
                siteMonitor = "https://auth.${domainName}";
              };
            }
            {
              "LLDAP - Manage user account" = {
                icon = "mdi-account";
                href = "https://lldap.${domainName}";
                siteMonitor = "https://lldap.${domainName}";
              };
            }
            {
              "Traefik Dashboard" = {
                icon = "traefik.svg";
                href = "https://traefik.${domainName}";
                siteMonitor = "https://traefik.${domainName}";
              };
            }
          ];
        }
        {
          monitoring = [
            {
              "Status" = {
                icon = "uptime-kuma.svg";
                href = "https://status.${domainName}";
                siteMonitor = "https://status.${domainName}";
                widget = {
                  type = "uptimekuma";
                  url = "http://localhost:4000";
                  slug = "red-fox";
                };
              };
            }
            {
              "Grafana" = {
                icon = "grafana.svg";
                href = "http://red-fox:2342";
                widget = {
                  type = "grafana";
                  url = "http://localhost:2342";
                  username = "admin";
                  password = "admin";
                };
              };
            }
            {
              "Prometheus" = {
                icon = "prometheus.svg";
                href = "http://red-fox:9001";
              };
            }
            {
              "Loki (Promtail)" = {
                icon = "loki.png";
                href = "http://red-fox:3031";
              };
            }
          ];
        }
        {
          tailnet = [
            {
              red-fox = {
                icon = "tailscale.svg";
                href = "https://${domainName}";
              };
            }
          ];
        }
      ];
    };

    services.traefik.dynamicConfigOptions.http = {
      services.homepage-dashboard = {
        loadBalancer.servers = [{url = "http://localhost:${toString cfg.port}";}];
      };

      routers.homepage-dashboard = {
        rule = "Host(`${domainName}`)";
        service = "homepage-dashboard";
        middlewares = ["auth"];
      };
    };
  };
}
