{ config, pkgs, theme, ... }:

{
  # GTK renderer
  # GTK4 Vulkan renderer is still noisy in AGS/GJS on some setups.
  # Force the OpenGL renderer to avoid vkAcquireNextImageKHR spam.
  home.sessionVariables = {
    GSK_RENDERER = "opengl";
  };

  # GTK
  gtk = {
    enable = true;

    theme = {
      name = theme.name;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme.override { color = "grey"; };
    };

    gtk3 = {
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme.override { color = "grey"; };
      };

      bookmarks = [
        "file:///home/mny315/Documents"
        "file:///home/mny315/Downloads"
        "file:///home/mny315/Music"
        "file:///home/mny315/Pictures"
        "file:///home/mny315/Videos"
        "file:///etc/nixos"
      ];

      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
        gtk-icon-theme-name = "Papirus-Dark";
        gtk-recent-files-enabled = 0;
        gtk-theme-name = theme.name;
      };

    };

    gtk4 = {
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme.override { color = "grey"; };
      };

      theme = null;

      extraConfig = {
        gtk-icon-theme-name = "Papirus-Dark";
        gtk-recent-files-enabled = 0;
      };

      # Libadwaita loads user CSS even when it selects its own theme.
      extraCss = ''
        @import url("file://${config.xdg.configHome}/ananke/gtk4-colors.css");
      '';
    };
  };

  # GTK theme files
  home.file = {
    ".themes/${theme.name}/index.theme".text = ''
      [Desktop Entry]
      Type=X-GNOME-Metatheme
      Name=${theme.name}
      Comment=Dark neutral theme with white text and neutral accent

      [X-GNOME-Metatheme]
      GtkTheme=${theme.name}
      IconTheme=Papirus-Dark
      CursorTheme=Bibata-Modern-Classic
    '';

    ".themes/${theme.name}/gtk-3.0/gtk.css".text = ''
      @import url("resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained-dark.css");
      ${import ./gtk3-style.nix { inherit theme; }}
    '';
    ".themes/${theme.name}/gtk-4.0/gtk.css".text = ''
      @import url("resource:///org/gtk/libgtk/theme/Default/Default-dark.css");
      ${import ./gtk4-style.nix { inherit theme; }}
    '';
  };

  # User directories
  xdg.userDirs = {
    enable = true;
    createDirectories = false;
    setSessionVariables = false;
  };

  # Cursor
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
  };

  # GNOME
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = theme.name;
      icon-theme = "Papirus-Dark";
      cursor-theme = "Bibata-Modern-Classic";
    };
  };
}
