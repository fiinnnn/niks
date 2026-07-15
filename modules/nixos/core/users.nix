{
  flake.modules.nixos.users = {
    users = {
      mutableUsers = false;

      users = {
        root = {
          isSystemUser = true;
        };

        finn = {
          isNormalUser = true;

          extraGroups = ["wheel" "networkmanager"];

          initialPassword = "password";
        };
      };
    };
    security.sudo.wheelNeedsPassword = false;
  };
}
