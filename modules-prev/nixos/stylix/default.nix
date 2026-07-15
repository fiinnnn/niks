{
  config,
  lib,
  namespace,
  pkgs,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.stylix;
in {
  options.${namespace}.stylix = {
    enable = mkBoolOpt false "Enable Stylix";
  };

  config = mkIf cfg.enable {
    stylix.enable = true;
    stylix.image = ./wallpaper.jpg;
    stylix.base16Scheme = {
      base00 = "#090E13";
      base01 = "#c4746e";
      base02 = "#c4b28a";
      base03 = "#8a9a7b";
      base04 = "#8ba4b0";
      base05 = "#c5c9c7";
      base06 = "#8ea4a2";
      base07 = "#c8c093";
      base08 = "#a4a7a4";
      base09 = "#e46876";
      base0A = "#e6c384";
      base0B = "#87a987";
      base0C = "#7fb4ca";
      base0D = "#938aa9";
      base0E = "#7aa89f";
      base0F = "#a292a3";
    };
    stylix.fonts = {
      monospace = {
        package = pkgs.nerd-fonts.iosevka;
        name = "Iosevka NF";
      };
    };
  };
}
# stylix.base16Scheme = {
#   base00 = "#181616";
#   base01 = "#0d0c0c";
#   base02 = "#223249";
#   base03 = "#54546D";
#   base04 = "#727169";
#   base05 = "#c5c9c5";
#   base06 = "#C8C093";
#   base07 = "#717C7C";
#   base08 = "#C34043";
#   base09 = "#FFA066";
#   base0A = "#C0A36E";
#   base0B = "#76946A";
#   base0C = "#6A9589";
#   base0D = "#7E9CD8";
#   base0E = "#957FB8";
#   base0F = "#D27E99";
# };

