{
  inputs,
  lib,
  pkgs,
  namespace,
  config,
  modulesPath,
  ...
}:
with lib;
with lib.${namespace}; {
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"

    ./disk-config.nix

    ./hardware-configuration.nix

    inputs.persist-retro.nixosModules.persist-retro
  ];

  age = {
    identityPaths = ["/persist/etc/ssh/ssh_host_ed25519_key"];
    secrets.tailscale-oauth.file = "${inputs.niks-secrets}/tailscale-oauth.age";
  };

  niks = {
    nix = enabled;
    impermanence = enabled;
    stylix = enabled;

    security.acme = enabled;

    services = {
      # -- base services --
      openssh = {
        enable = true;
        openFirewall = false;
      };

      tailscale = {
        enable = true;
        enableSsh = true;
        advertiseTags = "tag:nixos";
        authKeyFile = config.age.secrets.tailscale-oauth.path;
      };

      fail2ban = enabled;

      # monitoring
      prometheus = enabled;
      loki = enabled;
      grafana = enabled;
      uptime-kuma = {
        enable = true;
        subdomain = "status";
      };

      # reverse proxy
      traefik = {
        enable = true;
        enableMetrics = true;
      };

      # auth
      lldap = {
        enable = true;
        subdomain = "lldap";
      };

      authelia = {
        enable = true;
        subdomain = "auth";
      };

      # -- web services --

      homepage-dashboard = {
        enable = true;
      };

      jellyfin = {
        enable = true;
        subdomain = "watch";
      };

      jellyseerr = {
        enable = true;
        subdomain = "seerr";
      };

      radarr = enabled;
      sonarr = enabled;
      prowlarr = enabled;
    };
  };

  environment.persistence."/persist".hideMounts = true;

  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = ["en_US.UTF-8/UTF-8" "de_DE.UTF-8/UTF-8"];
  };

  boot.loader.grub = {
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  security.sudo.wheelNeedsPassword = false;

  environment = {
    systemPackages = with pkgs; [
      curl
      dnsutils
      gitMinimal
      htop
      jq
      neovim
    ];
  };

  networking = {
    firewall = enabled;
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

  snowfallorg.users.finn.admin = true;
  users.allowNoPasswordLogin = true;

  time.timeZone = "UTC";

  system.stateVersion = "23.11";
}
