{ ... }:

{
  # MIME applications
  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      # Thunar
      "inode/directory" = "thunar.desktop";

      # Blender
      "application/x-blender" = "blender.desktop";

      # MPV
      "video/mp4" = "mpv.desktop";
      "video/quicktime" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";

      # PortProtonQt
      "application/x-ms-dos-executable" = "ru.linux_gaming.PortProtonQt.desktop";
      "application/x-msdownload" = "ru.linux_gaming.PortProtonQt.desktop";
      "application/x-msi" = "ru.linux_gaming.PortProtonQt.desktop";
      "application/vnd.microsoft.portable-executable" = "ru.linux_gaming.PortProtonQt.desktop";
      "application/x-bat" = "ru.linux_gaming.PortProtonQt.desktop";

      # File Roller
      "application/zip" = "org.gnome.FileRoller.desktop";
      "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
      "application/x-bzip-compressed-tar" = "org.gnome.FileRoller.desktop";
      "application/x-bzip1-compressed-tar" = "org.gnome.FileRoller.desktop";
      "application/x-compressed-tar" = "org.gnome.FileRoller.desktop";
      "application/x-rar" = "org.gnome.FileRoller.desktop";
      "application/vnd.rar" = "org.gnome.FileRoller.desktop";
      "application/x-tar" = "org.gnome.FileRoller.desktop";
      "application/x-xz-compressed-tar" = "org.gnome.FileRoller.desktop";

      # Google Chrome
      "application/xhtml+xml" = "google-chrome.desktop";
      "text/html" = "google-chrome.desktop";
      "x-scheme-handler/about" = "google-chrome.desktop";
      "x-scheme-handler/chrome" = "google-chrome.desktop";
      "x-scheme-handler/http" = "google-chrome.desktop";
      "x-scheme-handler/https" = "google-chrome.desktop";
      "x-scheme-handler/mailto" = "google-chrome.desktop";
      "x-scheme-handler/unknown" = "google-chrome.desktop";

      # Materialgram
      "x-scheme-handler/tg" = "io.github.kukuruzka165.materialgram.desktop";
      "x-scheme-handler/tonsite" = "io.github.kukuruzka165.materialgram.desktop";
    };
  };
}
