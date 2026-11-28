{ theme }:

''
  ${import ./gtk4-style.nix { inherit theme; }}
  * {
    text-shadow: none;
    box-shadow: none;
  }

  window,
  window.background,
  dialog,
  messagedialog,
  assistant,
  .csd,
  popover,
  popover.background,
  menu,
  .menu,
  .context-menu,
  paned,
  notebook,
  stack,
  viewport,
  scrolledwindow,
  textview,
  textview text,
  treeview,
  treeview.view,
  iconview,
  list,
  listview,
  gridview,
  columnview,
  flowbox,
  .standard-view {
    background-color: @nt_bg;
    background-image: none;
    color: @nt_fg;
  }

  headerbar,
  .titlebar,
  toolbar,
  menubar,
  statusbar,
  actionbar,
  searchbar,
  revealer,
  placessidebar,
  placessidebar viewport,
  placessidebar list,
  placessidebar row,
  sidebar,
  .sidebar,
  .sidebar list,
  .sidebar row,
  .sidebar .view,
  .path-bar {
    background-color: @nt_bg_alt;
    background-image: none;
    color: @nt_fg;
    border-color: @nt_border;
  }

  button,
  dropdown button,
  stackswitcher button,
  treeview header button {
    background-color: alpha(@nt_bg_soft, 0.72);
    background-image: none;
    color: @nt_fg;
    border: 1px solid alpha(@nt_border, 0.42);
    border-radius: 8px;
    padding: 4px 10px;
    min-height: 24px;
    min-width: 0;
    text-shadow: none;
    box-shadow: none;
    outline-style: none;
    outline-width: 0;
    outline-offset: 0;
    outline-color: transparent;
  }

  entry,
  spinbutton,
  combobox,
  combobox box,
  dropdown,
  tab,
  switch,
  scale,
  scrollbar,
  scrollbar slider {
    background-color: @nt_bg_soft;
    background-image: none;
    color: @nt_fg;
    border-color: @nt_border;
    border-radius: 10px;
    text-shadow: none;
    box-shadow: none;
  }

  progressbar,
  progressbar trough,
  levelbar,
  levelbar trough {
    background-color: @nt_bg_soft;
    background-image: none;
    color: @nt_fg;
    border-color: @nt_border;
  }

  progressbar progress,
  levelbar block.filled {
    background-color: @nt_selected_hover;
    background-image: none;
    border-color: @nt_fg_dim;
  }

  button:hover,
  entry:focus,
  spinbutton:focus,
  combobox:hover,
  dropdown button:hover,
  stackswitcher button:hover,
  tab:hover,
  row:hover,
  list row:hover,
  listview row:hover,
  gridview child:hover,
  columnview row:hover,
  flowbox child:hover,
  placessidebar row:hover,
  sidebar row:hover,
  .sidebar row:hover,
  treeview:hover,
  treeview.view:hover {
    background-color: @nt_bg_hover;
    background-image: none;
    color: @nt_fg;
    border-color: alpha(@nt_fg_dim, 0.55);
  }

  button:focus,
  button.default,
  button.suggested-action,
  dropdown button:focus,
  stackswitcher button:focus {
    background-color: alpha(@nt_bg_soft, 0.72);
    background-image: none;
    color: @nt_fg;
    border: 1px solid alpha(@nt_border, 0.42);
    border-radius: 8px;
    padding: 4px 10px;
    min-height: 24px;
    min-width: 0;
    outline-style: none;
    outline-width: 0;
    outline-offset: 0;
    outline-color: transparent;
    box-shadow: none;
  }

  button:focus:hover,
  button.default:hover,
  button.suggested-action:hover,
  dropdown button:focus:hover,
  stackswitcher button:focus:hover {
    background-color: @nt_bg_hover;
    background-image: none;
    color: @nt_fg;
    border: 1px solid alpha(@nt_fg_dim, 0.55);
    box-shadow: none;
  }

  button:checked,
  button:active,
  switch:checked,
  check:checked,
  radio:checked,
  row:selected,
  row:selected:hover,
  list row:selected,
  list row:selected:hover,
  listview row:selected,
  listview row:selected:hover,
  gridview child:selected,
  gridview child:selected:hover,
  columnview row:selected,
  columnview row:selected:hover,
  flowbox child:selected,
  flowbox child:selected:hover,
  placessidebar row:selected,
  placessidebar row:selected:hover,
  placessidebar row:selected:focus,
  sidebar row:selected,
  sidebar row:selected:hover,
  .sidebar row:selected,
  .sidebar row:selected:hover,
  treeview:selected,
  treeview:selected:focus,
  treeview.view:selected,
  treeview.view:selected:focus {
    background-color: @nt_selected;
    background-image: none;
    color: @nt_fg;
    border-color: @nt_fg_dim;
  }

  button:checked:hover,
  button:active:hover,
  row:selected:hover,
  list row:selected:hover,
  listview row:selected:hover,
  gridview child:selected:hover,
  columnview row:selected:hover,
  flowbox child:selected:hover,
  placessidebar row:selected:hover,
  sidebar row:selected:hover,
  .sidebar row:selected:hover,
  treeview:selected:hover,
  treeview.view:selected:hover {
    background-color: @nt_selected_hover;
    background-image: none;
    color: @nt_fg;
    border-color: @nt_fg;
  }

  label,
  cellview,
  treeview header button label,
  placessidebar row label,
  sidebar row label,
  .sidebar row label,
  text,
  .title {
    color: @nt_fg;
  }

  label:disabled,
  button:disabled,
  entry:disabled,
  spinbutton:disabled,
  combobox:disabled,
  row:disabled,
  .dim-label {
    color: @nt_fg_dim;
  }

  separator,
  frame,
  border,
  treeview header button,
  scrolledwindow,
  notebook > header,
  headerbar,
  toolbar,
  actionbar,
  statusbar {
    border-color: @nt_border;
  }

  tooltip,
  tooltip.background {
    background-color: @nt_bg_soft;
    background-image: none;
    color: @nt_fg;
    border-color: @nt_border;
  }

  tooltip label {
    color: @nt_fg;
  }

  /* Transparent popup windows preserve rounded menu corners. */
  window.popup,
  window.popup.background,
  window.background.popup {
    background-color: transparent;
    background-image: none;
    border-radius: 16px;
    box-shadow: none;
  }

  window.popup > menu,
  window.popup menu,
  menu,
  .menu,
  .context-menu {
    background-color: alpha(@nt_bg_alt, 0.74);
    background-image: none;
    color: @nt_fg;
    border: 1px solid alpha(@nt_border, 0.65);
    border-radius: 16px;
    padding: 7px;
    box-shadow: none;
  }

  menu menuitem,
  .menu menuitem,
  .context-menu menuitem {
    background-color: transparent;
    background-image: none;
    color: @nt_fg;
    border-radius: 11px;
    padding: 6px 10px;
  }

  menu menuitem:hover,
  menu menuitem:focus,
  .menu menuitem:hover,
  .menu menuitem:focus,
  .context-menu menuitem:hover,
  .context-menu menuitem:focus {
    background-color: alpha(@nt_selected_hover, 0.72);
    background-image: none;
    color: @nt_fg;
  }

  menu menuitem:disabled,
  .menu menuitem:disabled,
  .context-menu menuitem:disabled,
  menu menuitem accelerator,
  .menu menuitem accelerator,
  .context-menu menuitem accelerator {
    color: @nt_fg_dim;
  }

  menu separator,
  .menu separator,
  .context-menu separator {
    background-color: alpha(@nt_border, 0.35);
    min-height: 1px;
    margin: 4px 6px;
  }

  /* Thunar file-pane background */
  .thunar .standard-view,
  .thunar .standard-view viewport,
  .thunar .standard-view scrolledwindow,
  .thunar .standard-view widget.view,
  .thunar .standard-view iconview.view,
  .thunar .standard-view treeview.view {
    background-color: @nt_bg;
    background-image: none;
    color: @nt_fg;
  }

  .thunar .standard-view widget.view,
  .thunar .standard-view iconview.view {
    border-radius: 0;
    padding: 0;
    margin: 0;
  }

  .thunar .standard-view widget.view:hover,
  .thunar .standard-view widget.view:focus,
  .thunar .standard-view widget.view:backdrop,
  .thunar .standard-view iconview.view:hover,
  .thunar .standard-view iconview.view:focus,
  .thunar .standard-view iconview.view:backdrop {
    background-color: @nt_bg;
    background-image: none;
    color: @nt_fg;
  }

  .thunar .standard-view widget.view:selected,
  .thunar .standard-view widget.view:selected:focus,
  .thunar .standard-view widget.view:selected:hover,
  .thunar .standard-view widget.view:selected:backdrop,
  .thunar .standard-view iconview.view:selected,
  .thunar .standard-view iconview.view:selected:focus,
  .thunar .standard-view iconview.view:selected:hover,
  .thunar .standard-view iconview.view:selected:backdrop {
    background-color: alpha(@nt_selected, 0.82);
    background-image: none;
    color: @nt_fg;
    border-color: alpha(@nt_fg_dim, 0.60);
    border-radius: 6px;
    box-shadow: none;
    outline-style: none;
    outline-width: 0;
  }

  .thunar .standard-view treeview.view:selected,
  .thunar .standard-view treeview.view:selected:focus,
  .thunar .standard-view treeview.view:selected:hover,
  .thunar .standard-view treeview.view:selected:backdrop {
    background-color: @nt_selected;
    background-image: none;
    color: @nt_fg;
    border-radius: 0;
    box-shadow: none;
    outline-style: none;
    outline-width: 0;
  }

  .thunar placessidebar row:selected,
  .thunar placessidebar row:selected:hover,
  .thunar placessidebar row:selected:focus,
  .thunar .sidebar row:selected,
  .thunar .sidebar row:selected:hover,
  .thunar .sidebar row:selected:focus {
    background-color: @nt_selected;
    background-image: none;
    color: @nt_fg;
    border-radius: 8px;
  }

  /* Thunar selection rectangle */
  .thunar .standard-view widget.view.rubberband,
  .thunar .standard-view widget.view.rubberband:hover,
  .thunar .standard-view widget.view.rubberband:focus,
  .thunar .standard-view widget.view.rubberband:backdrop,
  .thunar .standard-view iconview.view rubberband,
  .thunar .standard-view iconview.view .rubberband,
  .thunar iconview.view rubberband,
  .thunar iconview.view .rubberband,
  iconview.view rubberband,
  iconview.view .rubberband {
    background-color: alpha(@nt_fg_dim, 0.035);
    background-image: none;
    border: 1px solid alpha(@nt_fg_dim, 0.50);
    border-radius: 0;
    box-shadow: none;
    outline-style: none;
    outline-width: 0;
  }


  /* Compact message dialog buttons */
  messagedialog buttonbox.dialog-action-area,
  dialog buttonbox.dialog-action-area,
  messagedialog .dialog-action-area,
  dialog .dialog-action-area {
    background-color: transparent;
    background-image: none;
    border-color: alpha(@nt_border, 0.30);
    padding: 4px 8px;
  }

  messagedialog buttonbox.dialog-action-area button,
  dialog buttonbox.dialog-action-area button,
  messagedialog .dialog-action-area button,
  dialog .dialog-action-area button {
    background-color: transparent;
    background-image: none;
    color: @nt_fg_dim;
    border: 1px solid alpha(@nt_border, 0.34);
    border-radius: 8px;
    padding: 4px 14px;
    margin: 5px 12px;
    min-width: 82px;
    min-height: 26px;
    box-shadow: none;
    outline-style: none;
    outline-width: 0;
    outline-offset: 0;
    outline-color: transparent;
  }

  messagedialog buttonbox.dialog-action-area button:hover,
  dialog buttonbox.dialog-action-area button:hover,
  messagedialog .dialog-action-area button:hover,
  dialog .dialog-action-area button:hover {
    background-color: alpha(@nt_bg_hover, 0.70);
    background-image: none;
    color: @nt_fg;
    border-color: alpha(@nt_fg_dim, 0.45);
    box-shadow: none;
  }

  messagedialog buttonbox.dialog-action-area button:focus,
  messagedialog buttonbox.dialog-action-area button.default,
  messagedialog buttonbox.dialog-action-area button.suggested-action,
  dialog buttonbox.dialog-action-area button:focus,
  dialog buttonbox.dialog-action-area button.default,
  dialog buttonbox.dialog-action-area button.suggested-action,
  messagedialog .dialog-action-area button:focus,
  messagedialog .dialog-action-area button.default,
  messagedialog .dialog-action-area button.suggested-action,
  dialog .dialog-action-area button:focus,
  dialog .dialog-action-area button.default,
  dialog .dialog-action-area button.suggested-action {
    background-color: transparent;
    background-image: none;
    color: @nt_fg_dim;
    border: 1px solid alpha(@nt_border, 0.34);
    border-radius: 8px;
    padding: 4px 14px;
    margin: 5px 12px;
    min-width: 82px;
    min-height: 26px;
    box-shadow: none;
    outline-style: none;
    outline-width: 0;
    outline-offset: 0;
    outline-color: transparent;
  }

  /* Square icon buttons */
  button.image-button {
    min-width: 24px;
    min-height: 24px;
    padding: 4px;
  }

  button,
  dropdown button,
  stackswitcher button,
  treeview header button {
    -gtk-outline-radius: 8px;
    outline-style: none;
    outline-width: 0;
    outline-offset: 0;
    outline-color: transparent;
    box-shadow: none;
  }
''
