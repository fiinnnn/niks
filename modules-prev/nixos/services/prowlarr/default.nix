{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.prowlarr;
in {
  options.${namespace}.services.prowlarr = {
    enable = mkBoolOpt false "Enable Prowlarr";
  };

  config = mkIf cfg.enable {
    services.prowlarr = {
      enable = true;
    };
  };
}
