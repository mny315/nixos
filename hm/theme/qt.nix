{ config, ... }:

{
  # Qt Widgets follow the same generated palette as GTK and Alacritty.
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "fusion";

    qt5ctSettings.Appearance = {
      style = "Fusion";
      icon_theme = "Papirus-Dark";
      custom_palette = true;
      color_scheme_path = "${config.xdg.configHome}/qt5ct/ananke.colors";
    };

    qt6ctSettings.Appearance = {
      style = "Fusion";
      icon_theme = "Papirus-Dark";
      custom_palette = true;
      color_scheme_path = "${config.xdg.configHome}/qt6ct/ananke.colors";
    };
  };
}
