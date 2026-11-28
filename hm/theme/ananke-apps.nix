{ config, lib, pkgs, theme, ... }:

{
  # Sync app themes with Ananke.
  programs.ananke.niriTheme.applicationTheme = pkgs.callPackage ./ananke-apps-apply.nix {
    configHome = config.xdg.configHome;
    dataHome = config.xdg.dataHome;
    gtk3Style = pkgs.writeText "ananke-gtk3.css" (import ./gtk3-style.nix { inherit theme; });
    gtk4Style = pkgs.writeText "ananke-gtk4.css" (import ./gtk4-style.nix { inherit theme; });
  };

  # Initialize palette files before apps start.
  home.activation.anankeApplicationTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p -- ${lib.escapeShellArg "${config.xdg.configHome}/ananke"}
    for palette in alacritty-colors.toml gtk4-colors.css; do
      target=${lib.escapeShellArg "${config.xdg.configHome}/ananke"}/"$palette"
      if [[ ! -e "$target" ]]; then
        run install -m 600 /dev/null "$target"
      fi
    done
  '';
}
