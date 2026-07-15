{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.cli.git;
in {
  options.${namespace}.cli.git = {
    enable = mkBoolOpt false "Enable Git";
    enableDelta = mkBoolOpt false "Enable delta";
  };

  config = mkIf cfg.enable {
    programs.git = {
      enable = true;
      delta = mkIf cfg.enableDelta {
        enable = true;
        options = {
          line-numbers = true;
          navigate = true;
        };
      };
    };
  };
}
