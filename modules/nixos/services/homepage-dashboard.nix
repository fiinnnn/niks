{lib, ...}: let
  inherit (lib) types mkOption;
in {
  flake.modules.nixos.homepage-dashboard = {config, ...}: let
    cfg = config.niks.services.homepage-dashboard;
  in {
    options.niks.services.homepage-dashboard = with types; {
      port = mkOption {
        type = int;
        default = 8082;
      };
    };

    config = {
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

        services = [
          {
            system = [
              {
                "Traefik Dashboard" = {
                  icon = "traefik.svg";
                  href = "http://${config.networking.hostName}/traefik";
                  siteMonitor = "http://${config.networking.hostName}/traefik";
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
          rule = "Host(`${config.networking.hostName}`) && !Path(`/traefik`)";
          service = "homepage-dashboard";
        };
      };
    };
  };
}
