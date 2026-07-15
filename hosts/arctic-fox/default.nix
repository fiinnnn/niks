{config, ...}: {
  nixosHosts.arctic-fox = {
    modules = with config.flake.modules.nixos; [
      home-manager
      desktop
    ];
  };

  flake.modules.nixos.host_arctic-fox = {
    time.timeZone = "Europe/Berlin";

    i18n = {
      defaultLocale = "en_US.UTF-8";
      supportedLocales = ["en_US.UTF-8/UTF-8" "de_DE.UTF-8/UTF-8"];
    };

    boot.loader.grub = {
      efiSupport = true;
      efiInstallAsRemovable = true;
    };

    system.stateVersion = "25.05";
  };
}
