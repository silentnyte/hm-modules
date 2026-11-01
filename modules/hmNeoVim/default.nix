{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.hmModules.hmNeoVim;
in {
  options.hmModules.hmNeoVim = {
    enable = mkEnableOption "Neovim text editor and configuration";
  };

  config = mkIf cfg.enable {
    home.shellAliases = {
      v = "nvim";
      vi = "nvim";
      vim = "nvim";
    };
    programs.nvf = {
      enable = true;
      enableManpages = true;
      settings.vim = {
        options = {
          autoindent = true;
          tabstop = 4;
          shiftwidth = 4;
        };

        globals = {
          mapleader = " ";
          maplocalleader = " ";
        };

        languages = {
          enableTreesitter = true;
        };

        lsp = {
          enable = true;
          formatOnSave = true;
        };

        lineNumberMode = "number";
        preventJunkFiles = true;
        clipboard = {
          enable = true;
          registers = "unnamedplus";
        };

        binds = {
          whichKey.enable = true;

          cheatsheet.enable = true;
        };
        startPlugins = [];

        statusline.lualine = {
          enable = true;
          integrations.breadcrumbs = {
            nvim-navic = {
              enable = true;
              alwaysRender = true;
            };
            navbuddy.enable = true;
          };
        };
        telescope.enable = true;
        autocomplete.nvim-cmp.enable = true;
        filetree.nvimTree.enable = true;

        ui = {
          colorizer.enable = true;
        };
      };
    };
  };
}
