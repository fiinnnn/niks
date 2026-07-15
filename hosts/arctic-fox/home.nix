{
  flake.modules.homeManager.host_arctic-fox = {pkgs, ...}: {
    home.packages = with pkgs; [
      neofetch
      kubeshark
    ];
  };
}
