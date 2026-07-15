{config, ...}: {
  nixosHosts.red-fox = {
    modules = with config.flake.modules.nixos; [
      traefik
      homepage-dashboard
    ];
  };

  flake.modules.nixos.host_red-fox = {config, ...}: {
    boot.loader.grub = {
      efiSupport = true;
      efiInstallAsRemovable = true;
    };

    time.timeZone = "UTC";

    i18n = {
      defaultLocale = "en_US.UTF-8";
      supportedLocales = ["en_US.UTF-8/UTF-8" "de_DE.UTF-8/UTF-8"];
    };

    age = {
      identityPaths = ["/persist/etc/ssh/ssh_host_ed25519_key"];
      rekey.hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFmYKnhUBhND68l57jhcoMwcVjJ4acKkjagRaQeyHQC7";
      secrets.tailscale-oauth.rekeyFile = ../../secrets/tailscale-oauth.age;
    };

    niks.services.tailscale = {
      enableSsh = true;
      authKeyFile = config.age.secrets.tailscale-oauth.path;
    };

    networking = {
      firewall.enable = true;
      useDHCP = false;
    };

    systemd = {
      network = {
        enable = true;
        wait-online.anyInterface = true;

        networks."10-wan" = {
          matchConfig.Name = "enp1s0";
          networkConfig = {
            DHCP = "ipv4";
            DNS = [
              "1.1.1.1#cloudflare-dns.com"
              "1.0.0.1#cloudflare-dns.com"
              "2606:4700:4700::1111#cloudflare-dns.com"
              "2606:4700:4700::1001#cloudflare-dns.com"
            ];
          };
          address = [
            "2a01:4f9:c010:d017::1/64"
          ];
          routes = [
            {Gateway = "fe80::1";}
          ];
        };
      };

      services.systemd-networkd.stopIfChanged = false;
      services.systemd-resolved.stopIfChanged = false;

      enableEmergencyMode = false;

      watchdog = {
        runtimeTime = "20s";
        rebootTime = "30s";
      };

      sleep.extraConfig = ''
        AllowSuspend=no
        AllowHibernation=no
      '';
    };

    system.stateVersion = "25.05";
  };
}
