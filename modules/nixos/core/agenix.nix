{inputs, ...}: {
  flake.modules.nixos.agenix = {config, ...}: {
    imports = [
      inputs.agenix.nixosModules.default
      inputs.agenix-rekey.nixosModules.default
    ];

    age.rekey = {
      masterIdentities = [../../../secrets/age-yubikey-identity.pub];
      storageMode = "local";
      localStorageDir = ../../../secrets/rekeyed/${config.networking.hostName};
    };
  };
}
