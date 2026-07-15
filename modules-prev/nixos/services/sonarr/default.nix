{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.sonarr;
in {
  options.${namespace}.services.sonarr = {
    enable = mkBoolOpt false "Enable Sonarr";
  };

  config = mkIf cfg.enable {
    services.sonarr = {
      enable = true;
      group = "media";
    };
  };
}
