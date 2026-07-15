{
  inputs,
  config,
  lib,
  namespace,
  domainName,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.services.lldap;
in {
  options.${namespace}.services.lldap = with types; {
    enable = mkBoolOpt false "Enable LLDAP";
    subdomain = mkOpt str null "Subdomain for reverse proxy";
    httpPort = mkOpt int 17170 "Port for LLDAP web interface";
    ldapPort = mkOpt int 3890 "Port for LDAP server";
  };

  config = mkIf cfg.enable {
    age.secrets = {
      lldap-jwt-secret = {
        file = "${inputs.niks-secrets}/lldap-jwt-secret.age";
      };
      lldap-key-seed = {
        file = "${inputs.niks-secrets}/lldap-key-seed.age";
      };
      lldap-user-pass = {
        file = "${inputs.niks-secrets}/lldap-user-pass.age";
      };
    };

    services.lldap = let
      base_dn =
        lib.strings.concatMapStringsSep "," (s: "dc=" + s) (lib.strings.splitString "." domainName);
    in {
      enable = true;
      settings = {
        http_host = "0.0.0.0";
        http_port = cfg.httpPort;

        ldap_host = "localhost";
        ldap_port = cfg.ldapPort;
        ldap_base_dn = base_dn;

        ldap_user_dn = "admin";
        ldap_user_email = "admin@fvos.de";
      };
    };

    systemd.services.lldap.serviceConfig = {
      LoadCredential = [
        "jwt-secret:${config.age.secrets.lldap-jwt-secret.path}"
        "key-seed:${config.age.secrets.lldap-key-seed.path}"
        "ldap-user-pass:${config.age.secrets.lldap-user-pass.path}"
      ];
      Environment = [
        "LLDAP_JWT_SECRET_FILE=%d/jwt-secret"
        "LLDAP_KEY_SEED_FILE=%d/key-seed"
        "LLDAP_LDAP_USER_PASS_FILE=%d/ldap-user-pass"
      ];
    };

    services.traefik.dynamicConfigOptions.http = {
      services.lldap = {
        loadBalancer.servers = [{url = "http://localhost:${toString cfg.httpPort}";}];
      };

      routers.lldap = {
        rule = "Host(`${cfg.subdomain}.${domainName}`)";
        service = "lldap";
      };
    };
  };
}
