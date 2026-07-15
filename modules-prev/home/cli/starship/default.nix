{
  config,
  lib,
  namespace,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.cli.starship;
in {
  options.${namespace}.cli.starship = {
    enable = mkBoolOpt false "Enable starship";
  };

  config = mkIf cfg.enable {
    programs.starship = {
      enable = true;
      settings = {
        add_newline = false;

        format = lib.concatStrings [
          "$hostname"
          "$username"
          "$directory"
          "$git_branch"
          "$git_commit"
          "$git_state"
          "$git_status"
          "$package"
          "$rust"
          "$nix_shell"
          "$jobs"
          "$character"
        ];

        directory = {
          style = "green";
        };

        git_branch = {
          style = "bold blue";
        };

        git_status = {
          style = "bold blue";

          conflicted = "[=$count](bold red)";
          ahead = "⇡\${count}";
          behind = "⇣\${count}";
          diverged = "⇕⇡\${ahead_count}⇣\${behind_count}";
          untracked = "[?$count](bold yellow)";
          stashed = "[\\$$count](bold green)";
          modified = "[!$count](bold yellow)";
          staged = "[+$count](bold green)";
          renamed = "»$count";
          deleted = "[✘$count](bold red)";
        };

        rust = {
          symbol = " ";
          format = "[\\[$symbol$version\\]]($style) ";
        };

        nix_shell = {
          format = "via [$symbol]($style)";
        };
      };
    };
  };
}
