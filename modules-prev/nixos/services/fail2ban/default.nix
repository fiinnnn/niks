{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.fail2ban;
in {
  options.${namespace}.services.fail2ban = {
    enable = mkBoolOpt false "Enable fail2ban";
  };

  config = mkIf cfg.enable {
    services.fail2ban = {
      enable = true;
      maxretry = 6;
      bantime = "10m";
    };

    environment.persist = {
      directories = [
        "/var/lib/fail2ban"
      ];
    };
  };
}
