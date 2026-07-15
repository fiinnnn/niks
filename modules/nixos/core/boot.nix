{
  flake.modules.nixos.boot = {
    boot.loader = {
      systemd-boot.enable = true;
    };
  };
}
