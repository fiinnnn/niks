{
  inputs,
  lib,
  config,
  ...
}: let
  inherit (lib) types mkOption;
in {
  options = let
    baseHostModule = {config, ...}: {
      options = {
        system = mkOption {
          type = types.str;
          default = "x86_64-linux";
        };

        modules = lib.mkOption {
          type = with types; listOf deferredModule;
          default = [];
        };

        nixpkgs = lib.mkOption {
          type = types.pathInStore;
        };
        pkgs = lib.mkOption {
          type = types.pkgs;
        };
      };
      config = {
        nixpkgs = inputs.nixpkgs;
        pkgs = import config.nixpkgs {
          inherit (config) system;
          config.allowUnfree = true;
        };
      };
    };

    hostTypeNixos = types.submodule [
      baseHostModule
      (
        {name, ...}: {
          modules = [
            config.flake.modules.nixos.core
            {
              networking.hostName = name;
            }
            (config.flake.modules.nixos."host_${name}" or {})
          ];
        }
      )
    ];
  in {
    nixosHosts = mkOption {type = types.attrsOf hostTypeNixos;};
  };

  config = {
    flake = {
      nixosConfigurations = let
        mkHost = _hostname: options:
          options.nixpkgs.lib.nixosSystem {
            inherit (options) system modules;
            specialArgs.inputs = inputs;
          };
      in
        lib.mapAttrs mkHost config.nixosHosts;
    };
  };
}
