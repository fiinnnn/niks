{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.radarr;
in {
  options.${namespace}.services.radarr = {
    enable = mkBoolOpt false "Enable Radarr";
  };

  config = mkIf cfg.enable {
    services.radarr = {
      enable = true;
      group = "media";
    };
  };
}
