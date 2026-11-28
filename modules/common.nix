{ pkgs, ... }:

{
  # Shared modules
  imports = [
    ./boot.nix
    ./services.nix
    ./niri.nix
    ./users.nix
    ./imv-fork.nix
    ./vless.nix
    ./portprotonqt.nix
  ];

  # Nix
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # System defaults
  system.stateVersion = "25.05";
  i18n.defaultLocale = "en_US.UTF-8";

  # Graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = true;
  };

  # Rebuild and cleanup aliases
  environment.shellAliases = {
    nrs = "nixos-rebuild switch --flake /etc/nixos#$(hostname) --no-write-lock-file --elevate=sudo -L";
    nrsu = "(cd /etc/nixos && nix flake update && nixos-rebuild switch --flake .#$(hostname) --no-write-lock-file --elevate=sudo -L)";
    # Keep two system generations.
    erase = "sudo nix-env --delete-generations +2 -p /nix/var/nix/profiles/system && sudo nix-collect-garbage";
  };

  # System editor
  environment.systemPackages = [ pkgs.nano ];
}
