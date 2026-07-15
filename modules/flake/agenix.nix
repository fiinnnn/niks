{
  inputs,
  self,
  ...
}: {
  flake.agenix-rekey = inputs.agenix-rekey.configure {
    userFlake = self;
    inherit (self) nixosConfigurations;
  };

  perSystem = {
    inputs',
    pkgs,
    ...
  }: {
    devshells.default = {
      packages = with pkgs; [
        inputs'.agenix-rekey.packages.default
        age-plugin-yubikey
      ];
    };
  };
}
