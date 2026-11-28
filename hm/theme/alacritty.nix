{ config, pkgs, theme, ... }:

{
  home.packages = [ pkgs.nerd-fonts.symbols-only ];

  fonts.fontconfig = {
    enable = true;
    configFile.nerd-font-fallback = {
      enable = true;
      priority = 53;
      settings.alias = {
        "@binding" = "strong";
        family = "IBM Plex Mono";
        accept.family = "Symbols Nerd Font Mono";
      };
    };
  };

  # Alacritty
  programs.alacritty.settings = {
    font = {
      size = 13.0;
      normal = {
        family = "IBM Plex Mono";
        style = "Regular";
      };
      bold = {
        family = "IBM Plex Mono";
        style = "Bold";
      };
      italic = {
        family = "IBM Plex Mono";
        style = "Italic";
      };
      bold_italic = {
        family = "IBM Plex Mono";
        style = "Bold Italic";
      };
    };

    # Keep the terminal palette live while retaining the configured ANSI colors.
    general = {
      live_config_reload = true;
      import = [
        (toString ((pkgs.formats.toml { }).generate "alacritty-base-colors.toml" {
          colors = import ./alacritty-colors.nix theme;
        }))
        "${config.xdg.configHome}/ananke/alacritty-colors.toml"
      ];
    };
  };
}
