{
  description = "NixOS Configuration Home Manager";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # CoreCycler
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

    # Private Ananke shell
    ananke = {
      url = "git+ssh://git@github.com/mny315/ananke.git?ref=main";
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

  # Host configurations
  outputs = inputs: import ./hosts inputs;
}
