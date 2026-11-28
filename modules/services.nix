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

  # Desktop services
  services.upower.enable = true;
  services.dbus.enable = true;
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  services.power-profiles-daemon.enable = true;
  services.fstrim.enable = true;

  # Disable GVfs mounts during Home Manager activation.
  systemd.services."home-manager-mny315".environment.GVFS_DISABLE_FUSE = "1";

  # Steam
  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraArgs = "-system-composer";
    };
    gamescopeSession.enable = true;
  };
}
