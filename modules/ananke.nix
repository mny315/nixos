{ config, inputs, lib, ... }:

{
  # Install Ananke in the Niri session
  imports = [ inputs.ananke.nixosModules.default ];
  programs.ananke = {
    enable = true;
    niriTheme.enable = true;
    lockOnSleep = true;

    # Preserve the previous idle delays for new Ananke profiles
    defaultSettings = {
      opacity = 0.8;
      blur = true;
      lock_screen = {
        auto_lock_seconds = 1000;
        screen_off_seconds = 30;
      };
    };
  };
  systemd.user.services.ananke.unitConfig.ConditionEnvironment = lib.mkForce "NIRI_SOCKET";

  # Sync the compositor's appearance with Ananke
  home-manager.users.mny315 = {
    imports = [ inputs.ananke.homeManagerModules.niriTheme ];
    programs.ananke.niriTheme = {
      enable = true;
      package = config.programs.niri.package;
    };
  };
}
