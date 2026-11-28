{
  # Niri shell and user configuration
  imports = [ ./ananke.nix ];
  home-manager.users.mny315.imports = [ ../hm/niri.nix ];

  # Compositor
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  # Input and portals
  services.libinput.enable = true;
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = false;
  };
}
