{
  description = "NixOS Configuration Home Manager";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    corecycler = {
      url = "github:Daaboulex/linux-corecycler";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home Manager
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Nixvim
    nixvim = {
      url = "github:nix-community/nixvim/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Obsidian Bar
    obsidian-bar = {
      url = "github:mny315/Obsidian-bar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Carlitos
    carlitos = {
      url = "github:mny315/Carlitos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Private Synaphe
    synaphe = {
      url = "git+ssh://git@github.com/mny315/Synaphe.git?ref=main";
      flake = false;
    };

    # HyperX Cloud III S audio switch
    hyperx-cloud-3-switchd = {
      url = "github:mny315/Hyperx-cloud-3-switchd";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # MSI Raider GE77 HX control
    ge77hx-conf = {
      url = "github:mny315/GE77HX_conf";
      flake = false;
    };

    # Image viewer: mny315/imv fork
    imv-fork = {
      url = "github:mny315/imv";
      flake = false;
    };

    # PortProtonQt
    portprotonqt-src = {
      url = "github:Boria138/PortProtonQt/v1.3.1";
      flake = false;
    };
  };

  outputs = { nixpkgs, home-manager, nixvim, ... } @ inputs: {
    # Hosts
    nixosConfigurations = builtins.mapAttrs (
      _: hostModule:
      nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };

        # Shared modules
        modules = [
          hostModule
          home-manager.nixosModules.home-manager
          ({ pkgs, ... }: {
            # Obsidian Bar
            environment.systemPackages = [
              inputs.obsidian-bar.packages.${pkgs.stdenv.hostPlatform.system}.default
            ];
            services.udev.packages = [
              inputs.obsidian-bar.packages.${pkgs.stdenv.hostPlatform.system}.default
            ];

            # Home Manager
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs.theme = import ./hm/theme/palette.nix;
              users.mny315.imports = [
                ./hm/home.nix
                nixvim.homeModules.nixvim
              ];
            };
          })
        ];
      }
    ) {
      laptop = ./hosts/laptop/configuration.nix;
      desktop = {
        imports = [
          ./hosts/desktop/configuration.nix
          ./modules/synaphe.nix
        ];
      };
    };
  };
}
