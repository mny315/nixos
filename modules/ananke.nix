{ config, inputs, lib, ... }:

{
  # Ananke
  imports = [ inputs.ananke.nixosModules.default ];
  programs.ananke = {
    enable = true;
    niriTheme.enable = true;
    lockOnSleep = true;

    # Defaults for new profiles
    defaultSettings = {
      opacity = 0.8;
      blur = true;
      lock_screen = {
        auto_lock_seconds = 1000;
        screen_off_seconds = 30;
      };
    };
  };

  # Start Ananke only in Niri.
  systemd.user.services.ananke.unitConfig.ConditionEnvironment = lib.mkForce "NIRI_SOCKET";

  # Niri theme
  home-manager.users.mny315 = {
    imports = [ inputs.ananke.homeManagerModules.niriTheme ];
    programs.ananke.niriTheme = {
      enable = true;
      package = config.programs.niri.package;
    };
  };
}
