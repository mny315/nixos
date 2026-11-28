{
  lib,
  writeShellApplication,
  coreutils,
  diffutils,
  glib,
  gsettings-desktop-schemas,
  jq,
  configHome,
  dataHome,
  gtk3Style,
  gtk4Style,
}:

writeShellApplication {
  # App theme update hook
  name = "ananke-application-theme";
  runtimeInputs = [ coreutils diffutils glib jq ];
  runtimeEnv.GSETTINGS_SCHEMA_DIR =
    "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}/glib-2.0/schemas";

  text = ''
    config_home=${lib.escapeShellArg configHome}
    themes_dir=${lib.escapeShellArg "${dataHome}/themes"}
    gtk_schema=org.gnome.desktop.interface

    # Accept legacy theme exports during a system switch.
    if ! jq -e 'has("applications")' "$1" >/dev/null; then
      exit 0
    fi

    # Validate colors and theme mode.
    values="$(jq -er '
      def color: type == "string" and test("^#[0-9a-f]{6}$");
      .applications
      | select(([.background, .raised, .hover, .selected, .outline, .foreground, .muted, .accent] | all(color))
          and (.light | type == "boolean"))
      | [.background, .raised, .hover, .selected, .outline, .foreground, .muted, .accent, .light]
      | @tsv
    ' "$1")"
    IFS=$'\t' read -r bg raised hover selected outline fg muted accent light <<< "$values"

    work="$(mktemp -d)"
    trap 'rm -rf -- "$work"' EXIT

    # Replace changed files atomically.
    replace_file() {
      local source="$1" target="$2" candidate
      if cmp -s -- "$source" "$target"; then
        return
      fi
      mkdir -p -- "$(dirname -- "$target")"
      candidate="$(mktemp -- "$target.XXXXXX")"
      cat -- "$source" > "$candidate"
      mv -fT -- "$candidate" "$target"
    }

    # Live Alacritty colors
    cat > "$work/alacritty.toml" <<EOF_ALACRITTY
    [colors.primary]
    background = "$bg"
    foreground = "$fg"

    [colors.cursor]
    text = "$bg"
    cursor = "$accent"

    [colors.vi_mode_cursor]
    text = "$bg"
    cursor = "$accent"

    [colors.selection]
    text = "$fg"
    background = "$selected"

    [colors.search.matches]
    foreground = "$fg"
    background = "$selected"

    [colors.search.focused_match]
    foreground = "$fg"
    background = "$hover"
    EOF_ALACRITTY
    replace_file "$work/alacritty.toml" "$config_home/ananke/alacritty-colors.toml"

    # Qt palette roles in QPalette order, with Accent last in Qt 6.
    qt_palette() {
      printf '%s, ' "$1" "$raised" "$hover" "$hover" "$outline" "$outline" "$1" "$fg" "$1" "$bg" "$raised" "$outline" "$selected" "$fg" "$accent" "$muted" "$raised" "$bg" "$raised" "$fg"
      printf '%s' "$muted"
      if [[ "$2" == qt6ct ]]; then
        printf ', %s' "$accent"
      fi
    }

    for toolkit in qt5ct qt6ct; do
      cat > "$work/qt.colors" <<EOF_QT
    [ColorScheme]
    active_colors=$(qt_palette "$fg" "$toolkit")
    inactive_colors=$(qt_palette "$fg" "$toolkit")
    disabled_colors=$(qt_palette "$muted" "$toolkit")
    EOF_QT
      replace_file "$work/qt.colors" "$config_home/$toolkit/ananke.colors"
    done

    # Select the GTK base theme for the current mode.
    gtk3_resource=gtk-contained-dark
    gtk4_resource=Default-dark
    if [[ "$light" == true ]]; then
      gtk3_resource=gtk-contained
      gtk4_resource=Default-light
    fi

    cat > "$work/gtk-palette.css" <<EOF_GTK_PALETTE
    @define-color nt_bg $bg;
    @define-color nt_bg_alt $raised;
    @define-color nt_bg_soft $raised;
    @define-color nt_bg_hover $hover;
    @define-color nt_selected $selected;
    @define-color nt_selected_hover $selected;
    @define-color nt_border $outline;
    @define-color nt_fg $fg;
    @define-color nt_fg_dim $muted;
    @define-color nt_fg_muted $muted;
    @define-color nt_accent $accent;
    EOF_GTK_PALETTE

    cat > "$work/gtk3.css" <<EOF_GTK3
    @import url("resource:///org/gtk/libgtk/theme/Adwaita/$gtk3_resource.css");
    @import url("file://${gtk3Style}");
    EOF_GTK3
    cat "$work/gtk-palette.css" >> "$work/gtk3.css"

    cat > "$work/gtk4.css" <<EOF_GTK4
    @import url("resource:///org/gtk/libgtk/theme/Default/$gtk4_resource.css");
    @import url("file://${gtk4Style}");
    EOF_GTK4
    cat "$work/gtk-palette.css" >> "$work/gtk4.css"

    cat >> "$work/gtk4.css" <<EOF_GTK4_PROPERTIES
    :root {
      --ananke-bg: $bg;
      --ananke-raised: $raised;
      --ananke-fg: $fg;
      --ananke-selected: $selected;
      --ananke-accent: $accent;
      --ananke-outline: $outline;
    }
    EOF_GTK4_PROPERTIES

    # Libadwaita colors for newly opened apps
    cat > "$work/gtk4-colors.css" <<EOF_LIBADWAITA
    :root {
      --window-bg-color: var(--ananke-bg, $bg);
      --window-fg-color: var(--ananke-fg, $fg);
      --view-bg-color: var(--ananke-bg, $bg);
      --view-fg-color: var(--ananke-fg, $fg);
      --headerbar-bg-color: var(--ananke-raised, $raised);
      --headerbar-fg-color: var(--ananke-fg, $fg);
      --headerbar-border-color: var(--ananke-outline, $outline);
      --sidebar-bg-color: var(--ananke-raised, $raised);
      --sidebar-fg-color: var(--ananke-fg, $fg);
      --popover-bg-color: var(--ananke-raised, $raised);
      --popover-fg-color: var(--ananke-fg, $fg);
      --card-bg-color: var(--ananke-raised, $raised);
      --card-fg-color: var(--ananke-fg, $fg);
      --accent-bg-color: var(--ananke-selected, $selected);
      --accent-fg-color: var(--ananke-fg, $fg);
      --accent-color: var(--ananke-accent, $accent);
    }
    EOF_LIBADWAITA
    replace_file "$work/gtk4-colors.css" "$config_home/ananke/gtk4-colors.css"

    current="$(gsettings get "$gtk_schema" gtk-theme)"
    case "$current" in
      "'Ananke-1'") current=Ananke-1; target=Ananke-2 ;;
      "'Ananke-2'") current=Ananke-2; target=Ananke-1 ;;
      *) current=; target=Ananke-1 ;;
    esac

    if [[ -n "$current" ]] \
      && cmp -s "$work/gtk3.css" "$themes_dir/$current/gtk-3.0/gtk.css" \
      && cmp -s "$work/gtk4.css" "$themes_dir/$current/gtk-4.0/gtk.css"; then
      exit 0
    fi

    for toolkit in 3 4; do
      for variant in gtk gtk-dark; do
        replace_file "$work/gtk$toolkit.css" "$themes_dir/$target/gtk-$toolkit.0/$variant.css"
      done
    done
    gsettings set "$gtk_schema" gtk-theme "$target"
  '';
}
