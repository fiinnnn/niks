{
  config,
  lib,
  namespace,
  pkgs,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.user;
in {
  options.${namespace}.user = with types; {
    name = mkOpt str "finn" "Username";
    fullName = mkOpt str "Finn Vos" "Full name";
    email = mkOpt str "finn@fvos.de" "Email";
    initialPassword = mkOpt str "password" "Initial password";
    extraGroups = mkOpt (listOf str) [] "Extra groups for the user";
  };

  config = {
    programs.zsh = {
      enable = true;
      autosuggestions.enable = true;
      histFile = "$XDG_CACHE_HOME/zsh.history";
    };

    users.users.${cfg.name} = {
      isNormalUser = true;

      inherit (cfg) name initialPassword extraGroups;

      home = "/home/${cfg.name}";
      group = "users";

      shell = pkgs.zsh;
    };
  };
}
