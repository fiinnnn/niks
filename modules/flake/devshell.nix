{inputs, ...}: {
  imports = [
    inputs.devshell.flakeModule
  ];

  perSystem = {
    self',
    pkgs,
    ...
  }: {
    devshells.default = {
      name = "niks";

      motd = ''
        {12}{bold}󱄅  niks config{reset}
        $(just)
      '';

      packages = with pkgs; [
        self'.formatter
        bitwarden-cli
        just
        nixos-anywhere
        nixd
        nix-output-monitor
        qemu
      ];
    };
  };
}
