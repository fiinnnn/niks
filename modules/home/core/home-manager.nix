{lib, ...}: {
  flake.modules.homeManager.home-manager = {config, ...}: {
    home = {
      username = lib.mkDefault "finn";
      homeDirectory = "/home/${config.home.username}";
      stateVersion = "25.05";
    };

    programs.home-manager.enable = true;
  };
}
