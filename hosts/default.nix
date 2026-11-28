{ nixpkgs, home-manager, ... } @ inputs:

{
  # Shared system modules
  nixosConfigurations = builtins.mapAttrs (
    _: hostModule:
    nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        hostModule
        home-manager.nixosModules.home-manager
        ../modules/home-manager.nix
      ];
    }
  ) {
    # Host-specific modules
    laptop = ./laptop/configuration.nix;
    desktop.imports = [
      ./desktop/configuration.nix
      ../modules/synaphe.nix
    ];
  };
}
