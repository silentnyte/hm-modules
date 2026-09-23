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
            name = "z";
            inherit (z) src;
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
            expansion = "| grep -i %";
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
    };

    home = {
      packages = with pkgs;
        [
          xclip
          less
          gnugrep
        ]
        ++ [
          bat
          bottom
          dust
          eza
          fd
          fzf
        ];

      shellAliases = {
        cat = "bat --paging=never";
        du = "dust";
        ls = "eza";
        ll = "eza -l";
        la = "eza -la";
        tree = "eza -T";
        xclip = "xclip -selection clipboard";
      };
    };
  };
}
