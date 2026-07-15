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
  cfg = config.${namespace}.services.authelia;
in {
  options.${namespace}.services.authelia = with types; {
    enable = mkBoolOpt false "Enable authelia";
    subdomain = mkOpt str null "Subdomain for reverse proxy";
    port = mkOpt int 9091 "Port for Authelia to bind to";
  };

  config = mkIf cfg.enable {
    age.secrets = {
      authelia-jwt-secret = {
        owner = "authelia-main";
        file = "${inputs.niks-secrets}/authelia-jwt-secret.age";
      };
      authelia-storage-encryption-key = {
        owner = "authelia-main";
        file = "${inputs.niks-secrets}/authelia-storage-encryption-key.age";
      };
      authelia-session-secret = {
        owner = "authelia-main";
        file = "${inputs.niks-secrets}/authelia-session-secret.age";
      };
      authelia-ldap-user-pass = {
        owner = "authelia-main";
        file = "${inputs.niks-secrets}/lldap-user-pass.age";
      };
    };

    services.authelia.instances.main = {
      enable = true;
      secrets = {
        jwtSecretFile = config.age.secrets.authelia-jwt-secret.path;
        storageEncryptionKeyFile = config.age.secrets.authelia-storage-encryption-key.path;
        sessionSecretFile = config.age.secrets.authelia-session-secret.path;
      };
      environmentVariables = {
        AUTHELIA_AUTHENTICATION_BACKEND_LDAP_PASSWORD_FILE = config.age.secrets.authelia-ldap-user-pass.path;
      };
      settings = {
        theme = "dark";

        server = {
          host = "127.0.0.1";
          port = cfg.port;
        };

        authentication_backend = {
          ldap = let
            ldapPort = toString config.services.lldap.settings.ldap_port;
            baseDN = config.services.lldap.settings.ldap_base_dn;
          in {
            implementation = "custom";
            url = "ldap://localhost:${ldapPort}";
            timeout = "5s";
            start_tls = false;
            base_dn = baseDN;
            username_attribute = "uid";
            additional_users_dn = "ou=people";
            users_filter = "(&(|({username_attribute}={input})({mail_attribute}={input}))(objectClass=person))";
            additional_groups_dn = "ou=groups";
            groups_filter = "(member={dn})";
            group_name_attribute = "cn";
            mail_attribute = "mail";
            display_name_attribute = "displayName";
            user = "uid=admin,ou=people,${baseDN}";
          };
        };

        access_control = {
          default_policy = "deny";
          rules = [
            {
              domain = ["${cfg.subdomain}.${domainName}"];
              policy = "bypass";
            }
            {
              domain = [domainName];
              policy = "one_factor";
            }
            {
              domain = ["*.${domainName}"];
              policy = "one_factor";
            }
          ];
        };

        session = {
          name = "authelia_session";
          expiration = "12h";
          inactivity = "45m";
          remember_me_duration = "1M";
          domain = "fvos.de";
          redis.host = "/run/redis-authelia-main/redis.sock";
        };

        regulation = {
          max_retries = 3;
          find_time = "5m";
          ban_time = "15m";
        };

        storage = {
          local = {
            path = "/var/lib/authelia-main/db.sqlite3";
          };
        };

        notifier = {
          disable_startup_check = false;
          filesystem = {
            filename = "/var/lib/authelia-main/notification.txt";
          };
        };
      };
    };

    systemd.services.authelia-main.after = ["lldap.service"];

    services.redis.servers.authelia-main = {
      enable = true;
      user = "authelia-main";
      port = 0;
      unixSocket = "/run/redis-authelia-main/redis.sock";
      unixSocketPerm = 600;
    };

    services.traefik.dynamicConfigOptions.http = {
      services.auth = {
        loadBalancer.servers = [{url = "http://localhost:${toString cfg.port}";}];
      };

      routers.auth = {
        rule = "Host(`${cfg.subdomain}.${domainName}`)";
        service = "auth";
      };

      middlewares.auth = {
        forwardAuth = let
          authelia_url = "http://localhost:${toString cfg.port}";
          authelia_domain = "https://${cfg.subdomain}.${domainName}";
        in {
          address = "${authelia_url}/api/verify?rd=${authelia_domain}";
          trustForwardHeader = true;
          authResponseHeaders = ["Remote-User" "Remote-Groups" "Remote-Name" "Remote-Email"];
        };
      };
    };

    environment.persist.directories = [
      "/var/lib/authelia-main"
      "/var/lib/redis-authelia-main"
    ];
  };
}
