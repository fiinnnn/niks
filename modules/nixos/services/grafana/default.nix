{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.grafana;
in {
  options.${namespace}.services.grafana = with types; {
    enable = mkBoolOpt false "Enable Grafana";
    port = mkOpt int 2342 "Port for Grafana";
  };

  config = mkIf cfg.enable {
    services.grafana = {
      enable = true;
      settings.server = {
        http_addr = "0.0.0.0";
        http_port = cfg.port;
      };
      provision.enable = true;
    };

    environment.persist.directories = [
      "/var/lib/grafana"
    ];
  };
}
