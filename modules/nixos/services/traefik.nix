{
  flake.modules.nixos.traefik = {...}: {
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

        entryPoints = {
          web = {
            address = ":80";
          };
        };
      };

      dynamicConfigOptions = {
        http = {
          routers.dashboard = {
            rule = "Path(`/traefik`)";
            service = "api@internal";
          };
        };
      };
    };

    systemd.services.traefik.serviceConfig.LogsDirectory = ["traefik"];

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
  };
}
