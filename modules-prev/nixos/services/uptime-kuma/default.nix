{
  config,
  lib,
  namespace,
  domainName,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.uptime-kuma;
in {
  options.${namespace}.services.uptime-kuma = with types; {
    enable = mkBoolOpt false "Enable uptime-kuma";
    subdomain = mkOpt str null "Subdomain for reverse proxy";
    port = mkOpt int 4000 "Port for uptime-kuma";
  };

  config = mkIf cfg.enable {
    services.uptime-kuma = {
      enable = true;
      settings = {
        PORT = toString cfg.port;
      };
    };

    services.traefik.dynamicConfigOptions.http = {
      services.uptime-kuma = {
        loadBalancer.servers = [{url = "http://localhost:${toString cfg.port}";}];
      };

      routers.status = {
        rule = "Host(`${cfg.subdomain}.${domainName}`)";
        service = "uptime-kuma";
        middlewares = ["auth"];
      };
    };
  };
}
