{
  lib,
  pkgs,
  config,
  ...
}:
with lib; let
  cfg = config.hmModules.hmShells;
in {
  options.hmModules.hmShells = {
    enable = mkEnableOption "Shell Support";
  };

  config = mkIf cfg.enable {
    programs = {
      bash.enable = true;
      zsh.enable = true;
      fish = {
        enable = true;
        shellInit = ''
          set fish_greeting "🐟"
          set sponge_delay 5
          set sponge_purge_only_on_exit true
          bind \cR _fzf_search_history
          fzf_configure_bindings --directory=è --history=\cR --processes=ô --variables=ë --git_status=ß --git_log=ø;
        '';
        plugins = with pkgs.fishPlugins; [
          {
            name = "fzf-fish";
            inherit (fzf-fish) src;
          }
          {
            name = "sponge";
            inherit (sponge) src;
          }
          {
            name = "autopair";
            inherit (autopair) src;
          }
        ];
        shellAbbrs = rec {
          C = {
            position = "anywhere";
            expansion = "| xclip %";
            setCursor = true;
          };
          L = {
            position = "anywhere";
            expansion = "% | less";
            setCursor = true;
          };
          G = {
            position = "anywhere";
            expansion = "| rg -i %";
            setCursor = true;
          };
          F = {
            position = "anywhere";
            expansion = "| fzf %";
            setCursor = true;
          };
          sctl = "systemctl";
          suctl = sctl + " --user";

          jctl = "journalctl";
          juctl = jctl + " --user";
        };
      };
      zoxide = {
        enable = true;
        enableFishIntegration = true;
        enableBashIntegration = true;
        enableZshIntegration = true;
      };
    };

    home = {
      sessionVariables = {
        FZF_DEFAULT_COMMAND = "fd --type f --strip-cwd-prefix --hidden --exclude .git";
        FZF_CTRL_T_COMMAND = "fd --type f --strip-cwd-prefix --hidden --exclude .git";
        FZF_ALT_C_COMMAND = "fd --type d --strip-cwd-prefix --hidden --exclude .git";
      };

      packages = with pkgs; [
        xclip
        wl-clipboard
        less

        # Rust/Go based replacements
        bat
        bottom
        delta
        dust
        eza
        fd
        fzf
        hyperfine
        procs
        ripgrep
        sd
        tealdeer
      ];

      shellAliases = {
        cat = "bat --paging=never";
        ls = "eza";
        ll = "eza -l";
        la = "eza -la";
        tree = "eza -T";
        xclip = "xclip -selection clipboard";
      };
    };
  };
}
