{ theme }:

# Shared GTK palette
''
  @define-color nt_bg ${theme.bg};
  @define-color nt_bg_alt ${theme.bgAlt};
  @define-color nt_bg_soft ${theme.bgSoft};
  @define-color nt_bg_hover ${theme.bgHover};
  @define-color nt_selected ${theme.selected};
  @define-color nt_selected_hover ${theme.selectedHover};
  @define-color nt_border ${theme.border};
  @define-color nt_fg ${theme.fg};
  @define-color nt_fg_dim ${theme.fgDim};
  @define-color nt_fg_muted ${theme.fgMuted};
  @define-color nt_accent ${theme.fgDim};
  @define-color nt_red ${theme.red};

  @define-color theme_bg_color @nt_bg;
  @define-color theme_fg_color @nt_fg;
  @define-color theme_base_color @nt_bg;
  @define-color theme_text_color @nt_fg;
  @define-color theme_selected_bg_color @nt_selected;
  @define-color theme_selected_fg_color @nt_fg;
  @define-color theme_unfocused_bg_color @nt_bg;
  @define-color theme_unfocused_fg_color @nt_fg_dim;
  @define-color theme_unfocused_base_color @nt_bg;
  @define-color theme_unfocused_text_color @nt_fg_dim;
  @define-color theme_unfocused_selected_bg_color @nt_bg_hover;
  @define-color theme_unfocused_selected_fg_color @nt_fg;
  @define-color insensitive_bg_color @nt_bg_soft;
  @define-color insensitive_fg_color @nt_fg_muted;
  @define-color insensitive_base_color @nt_bg_soft;
  @define-color borders @nt_border;
  @define-color unfocused_borders @nt_border;
  @define-color warning_color @nt_fg;
  @define-color error_color @nt_red;
  @define-color success_color ${theme.green};

  @define-color window_bg_color @nt_bg;
  @define-color window_fg_color @nt_fg;
  @define-color view_bg_color @nt_bg;
  @define-color view_fg_color @nt_fg;
  @define-color headerbar_bg_color @nt_bg_alt;
  @define-color headerbar_fg_color @nt_fg;
  @define-color headerbar_border_color @nt_border;
  @define-color headerbar_backdrop_color @nt_bg;
  @define-color popover_bg_color @nt_bg_soft;
  @define-color popover_fg_color @nt_fg;
  @define-color card_bg_color @nt_bg_soft;
  @define-color card_fg_color @nt_fg;
  @define-color sidebar_bg_color @nt_bg_alt;
  @define-color sidebar_fg_color @nt_fg;
  @define-color sidebar_backdrop_color @nt_bg;
  @define-color sidebar_border_color @nt_border;
  @define-color accent_bg_color @nt_selected_hover;
  @define-color accent_fg_color @nt_fg;
  @define-color accent_color @nt_accent;
  @define-color destructive_bg_color @nt_red;
  @define-color destructive_fg_color @nt_fg;
''
