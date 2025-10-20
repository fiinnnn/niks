{
  config,
  pkgs,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.nix;
in {
  options.${namespace}.nix = with types; {
    enable = mkBoolOpt true "Whether or not to manage nix configuration";
    diffActivation = mkBoolOpt true "Show diff to current system on activation";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      nvd
    ];

    nix = {
      package = pkgs.nix;

      settings = {
        experimental-features = "nix-command flakes";
        http-connections = 50;
        auto-optimise-store = true;
        trusted-users = ["root" "@wheel"];
      };

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 30d";
      };
    };

    system.activationScripts.diff = mkIf cfg.diffActivation {
      supportsDryActivation = true;
      text = ''
        if [[ -e /run/current-system ]]; then
          echo "--- diff to current-system"
          ${pkgs.nvd}/bin/nvd --nix-bin-dir=${config.nix.package}/bin diff /run/current-system "$systemConfig"
          echo "---"
        fi
      '';
    };
  };
}
