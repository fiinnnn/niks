{
  inputs,
  system,
  ...
}: let
  checks = inputs.deploy-rs.lib.${system}.deployChecks inputs.self.deploy;
  deploy-activate = checks.deploy-activate;
in
  deploy-activate
