{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.collections.workstation;
in {
  options.${namespace}.collections.workstation = {
    enable = mkBoolOpt false "Enable workstation collection";
  };

  config = mkIf cfg.enable {
    niks = {
      cli = {
        direnv = enabled;
        git = {
          enable = true;
          enableDelta = true;
        };
        ghostty = enabled;
      };
      desktop = {
        sway = enabled;
        waybar = enabled;
      };
    };
  };
}
