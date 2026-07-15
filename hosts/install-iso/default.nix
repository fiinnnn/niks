{inputs, ...}: {
  nixosHosts.install-iso = {
    modules = [
      inputs.determinate.nixosModules.default
    ];
  };

  flake.modules.nixos.host_install-iso = {
    modulesPath,
    pkgs,
    ...
  }: {
    imports = [
      "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
    ];

    environment.systemPackages = with pkgs; [
      git
      gum
      (
        writeShellScriptBin "test-install" (builtins.readFile ./test-install.sh)
      )
    ];

    system.stateVersion = "25.05";
  };
}
