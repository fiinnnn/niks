{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        disko.follows = "disko";
      };
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
    };

    persist-retro = {
      url = "github:Geometer1729/persist-retro";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
  };

  # outputs = inputs: let
  #   lib = inputs.snowfall-lib.mkLib {
  #     inherit inputs;
  #     src = ./.;
  #
  #     snowfall = {
  #       meta = {
  #         name = "niks";
  #         title = "Nix config";
  #       };
  #
  #       namespace = "niks";
  #     };
  #   };
  # in
  #   lib.mkFlake {
  #     formatter.x86_64-linux = inputs.nixpkgs.legacyPackages.x86_64-linux.alejandra;
  #
  #     alias.shells = {
  #       default = "dev";
  #     };
  #
  #     systems.modules.nixos = with inputs; [
  #       agenix.nixosModules.default
  #       disko.nixosModules.disko
  #       home-manager.nixosModules.home-manager
  #       impermanence.nixosModules.impermanence
  #       stylix.nixosModules.stylix
  #     ];
  #
  #     systems.hosts = {
  #       red-fox.specialArgs = {
  #         domainName = "fvos.de";
  #       };
  #
  #       arctic-fox.specialArgs = {
  #         domainName = "";
  #       };
  #     };
  #
  #     deploy = lib.mkDeploy {
  #       inherit (inputs) self;
  #       hosts = {
  #         red-fox = {
  #           hostname = "red-fox";
  #         };
  #       };
  #     };
  #   };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux"];

      imports = with inputs; [
        git-hooks-nix.flakeModule
        (import-tree [./modules ./hosts])
      ];

      perSystem = {pkgs, ...}: {
        formatter = pkgs.alejandra;

        pre-commit.settings.hooks = {
          alejandra.enable = true;
          deadnix.enable = true;
        };
      };
    };
}
