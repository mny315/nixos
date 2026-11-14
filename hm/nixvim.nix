{ config, lib, pkgs, ... }:

let
  # Use the upstream release with the bottom-fill setting until Nixpkgs catches up.
  neovide = if lib.versionOlder pkgs.neovide.version "0.17.2"
    then pkgs.neovide.overrideAttrs {
      version = "0.17.2";
      src = pkgs.fetchFromGitHub {
        owner = "neovide";
        repo = "neovide";
        tag = "0.17.2";
        hash = "sha256-y8lq7zlul47sEZMfVJ54OwM5XJmnZmLlRN/ENVbG6Oc=";
      };
      cargoHash = "sha256-QPk6wmU3W/OOEhEFSX1T07jTK9dkkzIDoIfPXCSqlOI=";
    }
    else pkgs.neovide;
in
{
  programs.neovide = {
    enable = true;
    package = neovide;
    settings = {
      neovim-bin = "${config.programs.nixvim.build.package}/bin/nvim";
      startup-message-capture = false;
    };
  };

  # Open files in the graphical editor; keep terminal nvim available in the shell.
  xdg.dataFile."applications/nvim.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Neovim
    Hidden=true
  '';

  xdg.mimeApps.defaultApplications = {
    "application/x-shellscript" = "neovide.desktop";
    "application/x-zerosize" = "neovide.desktop";
    "application/xml" = "neovide.desktop";
    "text/css" = "neovide.desktop";
    "text/plain" = "neovide.desktop";
    "text/x-python3" = "neovide.desktop";
    "text/x-shellscript" = "neovide.desktop";
  };

  # Nixvim
  programs.nixvim = {
    enable = true;
    # Use the same pinned Nixpkgs revision as the host and Home Manager.
    nixpkgs.source = pkgs.path;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    opts = {
      number = true;
      relativenumber = true;

      shiftwidth = 2;
      expandtab = true;
      smartindent = true;

      termguicolors = true;
      confirm = true;

      guifont = "IBM Plex Mono:h14";
    };

    keymaps = [
      {
        mode = "n";
        key = "<C-s>";
        action = "<cmd>write<CR>";
        options = {
          silent = true;
        };
      }
      {
        mode = "i";
        key = "<C-s>";
        action = "<Esc><cmd>write<CR>";
        options = {
          silent = true;
        };
      }
      {
        mode = "v";
        key = "<C-s>";
        action = "<Esc><cmd>write<CR>";
        options = {
          silent = true;
        };
      }
    ];

    plugins = {
      lualine.enable = true;
      telescope = {
        enable = true;
        extensions.ui-select.enable = true;
      };
      treesitter.enable = true;

      web-devicons.enable = true;

      indent-blankline = {
        enable = true;
        settings = {
          indent.char = "│";
          scope = {
            enabled = true;
            show_start = true;
          };
        };
      };

      nui.enable = true;
      notify.enable = true;

      noice = {
        enable = true;
        settings = {
          presets = {
            bottom_search = true;
            command_palette = true;
            long_message_to_split = true;
            inc_rename = true;
            lsp_doc_border = true;
          };

          notify = {
            enabled = true;
          };
        };
      };

      dressing = {
        enable = true;
        settings.select.backend = [ "telescope" "nui" "builtin" ];
      };

      lsp = {
        enable = true;
        servers = {
          nil_ls.enable = true;
          lua_ls.enable = true;
          pyright.enable = true;
        };
      };

      cmp = {
        enable = true;
        autoEnableSources = true;
        settings.sources = [
          { name = "nvim_lsp"; }
          { name = "path"; }
          { name = "buffer"; }
        ];
      };
    };

    extraPlugins = with pkgs.vimPlugins; [
      vim-lastplace
    ];

    globals = {
      neovide_fill_bottom_background = false;
      lastplace_ignore_buftype = "quickfix,nofile,help";
      lastplace_ignore_filetype = "gitcommit,gitrebase,svn,hgcommit";
      lastplace_open_folds = 1;
    };
  };
}
