{
  config,
  lib,
  namespace,
  domainName,
  pkgs,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.jellyfin;
in {
  options.${namespace}.services.jellyfin = with types; {
    enable = mkBoolOpt false "Enable Jellyfin";
    subdomain = mkOpt str null "Subdomain for reverse proxy";
  };

  config = mkIf cfg.enable {
    services.jellyfin = {
      enable = true;
      group = "media";
    };

    users.groups.media = {};

    environment.systemPackages = [
      pkgs.${namespace}.jellyfin-plugin-ldapauth
    ];

    systemd.tmpfiles.rules = [
      "C+ /var/lib/jellyfin/plugins/ldapauth 755 jellyfin jellyfin - ${pkgs.${namespace}.jellyfin-plugin-ldapauth}"
      "d /persist/media/movies 0770 - media - -"
      "d /persist/media/series 0770 - media - -"
    ];

    services.traefik.dynamicConfigOptions.http = {
      services.jellyfin = {
        loadBalancer.servers = [{url = "http://localhost:8096";}];
      };

      routers.jellyfin = {
        rule = "Host(`${cfg.subdomain}.${domainName}`)";
        service = "jellyfin";
        middlewares = ["auth"];
      };
    };

    environment.persist.directories = [
      "/var/lib/jellyfin"
    ];
  };
}
