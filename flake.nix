{
  description = "NixOS configuration - Main PC";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      main-pc = nixpkgs.lib.nixosSystem {
        inherit system;

        modules = [
          ./hosts/main-pc

          home-manager.nixosModules.home-manager

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.cxl = import ./home/cxl;
            };
          }
        ];
      };
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;

      packages.${system}.main-pc-iso = main-pc.config.system.build.images.iso;

      nixosConfigurations.main-pc = main-pc;
    };
}
