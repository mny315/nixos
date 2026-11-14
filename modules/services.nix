{ pkgs, ... }:

{
  # Sound
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Network
  networking.networkmanager.enable = true;

  # Services
  services.upower.enable = true;
  services.dbus.enable = true;
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  # Home Manager uses a temporary D-Bus while applying dconf settings.
  # Keep that temporary GVfs instance from leaving a dead ~/.gvfs mount.
  systemd.services."home-manager-mny315".environment.GVFS_DISABLE_FUSE = "1";
  services.tumbler.enable = true;
  services.power-profiles-daemon.enable = true;
  services.fstrim.enable = true;
  # Steam
  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraArgs = "-system-composer";
    };
    gamescopeSession.enable = true;
  };
}
