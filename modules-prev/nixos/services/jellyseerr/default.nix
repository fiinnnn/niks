{
  config,
  lib,
  namespace,
  domainName,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.jellyseerr;
in {
  options.${namespace}.services.jellyseerr = with types; {
    enable = mkBoolOpt false "Enable Jellyseerr";
    subdomain = mkOpt str null "Subdomain for reverse proxy";
    port = mkOpt int 5055 "Port for jellyseerr to bind to";
  };

  config = mkIf cfg.enable {
    services.jellyseerr = {
      enable = true;
    };

    services.traefik.dynamicConfigOptions.http = {
      services.jellyseerr = {
        loadBalancer.servers = [{url = "http://localhost:${toString cfg.port}";}];
      };

      routers.jellyseerr = {
        rule = "Host(`${cfg.subdomain}.${domainName}`)";
        service = "jellyseerr";
        middlewares = ["auth"];
      };
    };
  };
}
