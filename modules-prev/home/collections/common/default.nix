{
  config,
  lib,
  namespace,
  pkgs,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.collections.common;
in {
  options.${namespace}.collections.common = {
    enable = mkBoolOpt false "Enable common collection";
  };

  config = mkIf cfg.enable {
    ${namespace} = {
      cli = {
        git = enabled;
        starship = enabled;
        zsh = enabled;
      };
    };

    programs = {
      bottom = enabled;
      neovim = enabled;
    };

    home.packages = with pkgs; [
      curl
      dnsutils
      jq
    ];
  };
}
