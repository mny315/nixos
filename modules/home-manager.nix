{ inputs, ... }:

{
  # Home Manager settings shared by both hosts
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs.theme = import ../hm/theme/palette.nix;
    users.mny315.imports = [
      ../hm/home.nix
      inputs.nixvim.homeModules.nixvim
    ];
  };
}
