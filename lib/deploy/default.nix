{
  lib,
  inputs,
}: let
  inherit (inputs) deploy-rs;
in {
  mkDeploy = {
    self,
    hosts,
  }: let
    names = builtins.attrNames hosts;
    nodes =
      lib.foldl
      (result: name: let
        host = self.nixosConfigurations.${name};
        inherit (host.pkgs) system;
      in
        result
        // {
          ${name} = {
            hostname = hosts.${name}.hostname;
            profiles = {
              system = {
                user = "root";
                path = deploy-rs.lib.${system}.activate.nixos host;
              };
            };
          };
        })
      {}
      names;
  in {inherit nodes;};
}
