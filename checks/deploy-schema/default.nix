{
  inputs,
  system,
  ...
}: let
  checks = inputs.deploy-rs.lib.${system}.deployChecks inputs.self.deploy;
  deploy-schema = checks.deploy-schema;
in
  deploy-schema
