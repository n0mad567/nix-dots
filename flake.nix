{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{
    self,
    nixpkgs,
    home-manager,
    zen-browser,
    ...
  }:
  let
    system = "x86_64-linux";

    mkHost = host: nixpkgs.lib.nixosSystem {
      inherit system;

      specialArgs = {
        inherit inputs host;
      };

      modules = [
        ./hosts/${host}

        home-manager.nixosModules.home-manager

        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          home-manager.extraSpecialArgs = { inherit host inputs; };

          home-manager.users.fletcher = import ./home/home.nix;
        }
      ];
    };
  in
  {
    nixosConfigurations = {
      desktop = mkHost "desktop";
      laptop = mkHost "laptop";
    };
  };
}
