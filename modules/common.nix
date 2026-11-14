{ pkgs, ... }:

{
  imports = [
    ./boot.nix
    ./services.nix
    ./niri.nix
    ./users.nix
    ./imv-fork.nix
    ./vless.nix
    ./portprotonqt.nix
  ];

  system.stateVersion = "25.05";
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  i18n.defaultLocale = "en_US.UTF-8";

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = true;
  };

  environment.shellAliases = {
    # Fetch/build as the user (including private SSH inputs); elevate for activation.
    nrs = "nixos-rebuild switch --flake /etc/nixos#$(hostname) --no-write-lock-file --elevate=sudo -L";
    # Preview pending builds/downloads, or build without activating the system.
    nrsu = "(cd /etc/nixos && nix flake update && nixos-rebuild switch --flake .#$(hostname) --no-write-lock-file --elevate=sudo -L)";
    # Keep the current system and one previous generation for rollback.
    erase = "sudo nix-env --delete-generations +2 -p /nix/var/nix/profiles/system && sudo nix-collect-garbage";
  };

  environment.systemPackages = [ pkgs.nano ];
}
