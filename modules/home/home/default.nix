{
  lib,
  namespace,
  osConfig ? {},
  ...
}:
with lib.${namespace}; {
  programs.home-manager = enabled;

  home.stateVersion = lib.mkDefault (osConfig.system.stateVersion or "23.11");
}
