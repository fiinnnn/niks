{
  config,
  lib,
  namespace,
  pkgs,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.cli.ghostty;
in {
  options.${namespace}.cli.ghostty = {
    enable = mkBoolOpt false "Enable Ghostty";
  };

  config = mkIf cfg.enable {
    programs.ghostty = {
      enable = true;
      settings = {
        window-decoration = false;
        theme = "Kanagawa Dragon";
        cursor-style = "block";
        shell-integration-features = "no-cursor";
      };
    };

    wayland.windowManager.sway.config.terminal = "${pkgs.ghostty}/bin/ghostty";

    stylix.targets.ghostty.enable = false;
  };
}
