{
  description = "NixOS configuration - Main PC";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Dock for Hyprland. Not a flake, just the files at a pinned commit.
    hyprland-dock = {
      url = "github:nick-friedrich/hyprland-dock";
      flake = false;
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      hyprland-dock,
      plasma-manager,
      sops-nix,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # Run a linter over the repo as a flake check, using the locked nixpkgs.
      mkLint =
        name: tools: command:
        pkgs.runCommand "check-${name}" { nativeBuildInputs = tools; } ''
          cd ${self}
          ${command}
          touch "$out"
        '';
    in
    {
      nixosConfigurations = {
        main-pc = nixpkgs.lib.nixosSystem {
          modules = [
            ./hosts/main-pc
            home-manager.nixosModules.home-manager
            sops-nix.nixosModules.sops
            {
              # `nixos-version --configuration-revision` says which commit is running.
              system.configurationRevision = self.rev or self.dirtyRev or null;

              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                extraSpecialArgs = { inherit hyprland-dock; };
                sharedModules = [ plasma-manager.homeModules.plasma-manager ];
                users.cxl = import ./home/cxl;
              };
            }
          ];
        };

        installer = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit self; };
          modules = [ ./hosts/installer ];
        };
      };

      packages.${system}.installer-iso = self.nixosConfigurations.installer.config.system.build.isoImage;

      devShells.${system} = import ./shells.nix { inherit pkgs; };

      checks.${system} = {
        nixfmt = mkLint "nixfmt" [ pkgs.nixfmt ] "find . -name '*.nix' -exec nixfmt --check {} +";
        statix = mkLint "statix" [ pkgs.statix ] "statix check .";
        # Refuse anything in secrets/ that sops has not encrypted.
        secrets = mkLint "secrets" [ pkgs.sops ] ''
          for f in secrets/*; do
            sops filestatus "$f" | grep -q '"encrypted":true' || { echo "$f is NOT encrypted"; exit 1; }
          done
        '';
        deadnix = mkLint "deadnix" [ pkgs.deadnix ] "deadnix --fail .";
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
