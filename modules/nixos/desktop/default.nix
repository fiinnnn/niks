{
  flake.modules.nixos.desktop = {pkgs, ...}: {
    users.users.finn.extraGroups = ["video"];

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    xdg.portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-wlr
        xdg-desktop-portal-gtk
      ];
    };

    fonts.packages = with pkgs; [
      nerd-fonts.iosevka
    ];

    services = {
      displayManager = {
        sddm = {
          enable = true;
          wayland.enable = true;
        };
        defaultSession = "sway";
      };

      libinput.enable = true;
    };

    programs.sway = {
      enable = true;

      xwayland.enable = true;
    };
  };
}
