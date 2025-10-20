{
  lib,
  stdenv,
  fetchurl,
  pkgs,
  ...
}:
stdenv.mkDerivation rec {
  pname = "jellyfin-plugin-ldapauth";
  version = "19.0.0.0";

  src = fetchurl {
    url = "https://repo.jellyfin.org/releases/plugin/ldap-authentication/ldap-authentication_${version}.zip";
    hash = "sha256-O4Nm9nBITJqx7OgmZndUtpc22RDZzN6QwQWme6RB6tk=";
  };

  nativeBuildInputs = [pkgs.unzip];

  unpackPhase = ''
    unzip $src
  '';

  installPhase = ''
    mkdir -p $out
    cp -R ./* $out/.
  '';

  meta = with lib; {
    description = "LDAP plugin for Jellyfin";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-ldapauth";
    license = licenses.mit;
  };
}
