{
  flake.modules.nixos.nix = {
    nixpkgs.config = {
      allowUnfree = true;
    };

    nix = {
      settings = {
        experimental-features = "nix-command flakes";

        max-jobs = "auto";

        auto-optimise-store = true;

        trusted-users = [
          "root"
          "@wheel"
        ];
      };
    };
  };
}
