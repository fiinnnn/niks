{
  lib,
  pkgs,
  config,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.tailscale;
in {
  options.${namespace}.services.tailscale = with types; {
    enable = mkBoolOpt false "Enable tailscale";
    enableSsh = mkBoolOpt false "Enable tailscale SSH";
    advertiseTags = mkOpt str "" "ACL tags to request on autostart";
    authKeyFile = mkOpt (nullOr path) null "Tailscale auth key file";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [tailscale];

    services.tailscale = {
      enable = true;
    };

    services.resolved.enable = true;

    systemd.services.tailscaled-autoconnect = mkIf (cfg.authKeyFile != null) {
      after = ["network-online.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];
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

        advertiseTagsArg = "--advertise-tags ${cfg.advertiseTags}";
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
}
