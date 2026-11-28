{ inputs, pkgs, ... }:

{
  # User
  users.users.mny315 = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "render"
      "gamemode"
    ];

    packages = with pkgs; [
      # Applications
      google-chrome
      qbittorrent-enhanced
      tauon

      # Utilities
      codex
      jdk17
    ];
  };

  # System packages
  environment.systemPackages = with pkgs; [
    # Desktop integration
    file-roller
    gnome-disk-utility
    materialgram
    udiskie
    wl-clip-persist
    wl-clipboard
    xwayland-satellite

    # Carlitos with system SQLite
    (inputs.carlitos.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ sqlite ];
    }))

    # Media and hardware tools
    ffmpeg
    lm_sensors

    # Archives and filesystems
    _7zz
    fscrypt
    libarchive
    unrar
    unzip
    zip

    # Development and runtime tools
    git
    python3
  ];

  programs = {
    # Thunar and Xfconf
    thunar = {
      enable = true;
      plugins = [
        pkgs.thunar-archive-plugin
        pkgs.thunar-volman
      ];
    };

    xfconf.enable = true;
  };

  # Fonts
  fonts.packages = with pkgs; [
    ibm-plex
    material-design-icons
  ];

  # Zsh
  programs.zsh.enable = true;
  environment.shells = [ pkgs.zsh ];
}
