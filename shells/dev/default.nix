{
  inputs,
  pkgs,
  system,
  ...
}: let
  inherit (inputs) agenix self;
in
  pkgs.mkShellNoCC {
    inherit (self.checks.${system}.pre-commit) shellHook;
    buildInputs = self.checks.${system}.pre-commit.enabledPackages;

    packages = with pkgs; [
      agenix.packages.${system}.default
      bitwarden-cli
      deploy-rs
      just
      nixos-anywhere
      nixd
      nix-output-monitor
    ];
  }
