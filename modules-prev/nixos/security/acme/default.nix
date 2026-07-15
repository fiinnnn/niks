{
  inputs,
  lib,
  config,
  namespace,
  domainName,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.security.acme;
in {
  options.${namespace}.security.acme = {
    enable = mkBoolOpt false "Enable ACME";
  };

  config = mkIf cfg.enable {
    age.secrets.digitalocean-auth-token = {
      group = "acme";
      file = "${inputs.niks-secrets}/digitalocean-auth-token.age";
    };

    security.acme = {
      acceptTerms = true;

      defaults = {
        email = "acme@fvos.de";
        group = "acme";
        dnsProvider = "digitalocean";
        credentialFiles = {
          DO_AUTH_TOKEN_FILE = config.age.secrets.digitalocean-auth-token.path;
        };
      };

      certs = {
        "${domainName}" = {
          extraDomainNames = ["*.${domainName}"];
        };
      };
    };

    users.groups.acme = {};

    environment.persist.directories = [
      "/var/lib/acme"
    ];
  };
}
