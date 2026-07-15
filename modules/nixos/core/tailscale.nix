{lib, ...}: let
  inherit (lib) types mkOption mkIf;
in {
  flake.modules.nixos.tailscale = {
    options,
    config,
    pkgs,
    ...
  }: let
    cfg = config.niks.services.tailscale;
  in {
    options.niks.services.tailscale = with types; {
      enableSsh = mkOption {
        type = bool;
        default = false;
        description = "Enable tailscale SSH";
      };

      authKeyFile = mkOption {
        type = nullOr path;
        default = null;
        description = "Tailscale auth key file";
      };
    };

    config = {
      environment.systemPackages = with pkgs; [tailscale];

      services.tailscale = {
        enable = true;
      };

      services.resolved.enable = true;

      systemd.services.tailscaled-autoconnect = mkIf (cfg.authKeyFile != null) {
        after = ["network-online.target"];
        wants = ["network-online.target"];
        wantedBy = ["mutli-user.target"];
        serviceConfig = {
          Type = "oneshot";
          Restart = "on-failure";
          RestartSec = "5";
        };

        script = with pkgs; let
          authKeyArg = "--auth-key 'file:${cfg.authKeyFile}'";

          sshArg =
            if cfg.enableSsh
            then "--ssh"
            else "";

          advertiseTagsArg = "--advertise-tags tag:nixos";
        in ''
          status=$(${config.systemd.package}/bin/systemctl show -P StatusText tailscaled.service)
          if [[ $status != Connected* ]]; then
            ${tailscale}/bin/tailscale up ${authKeyArg} ${sshArg} ${advertiseTagsArg}
          fi
        '';
      };

      environment.persist.directories = [
        "/var/lib/tailscale"
      ];
    };
  };
}
