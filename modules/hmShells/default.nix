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
    enable = mkEnableOption "User shell environments (Bash, Fish, Zsh) and interactive CLI configurations";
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
        xclip # X11 clipboard CLI
        wl-clipboard # Wayland clipboard CLI (wl-copy / wl-paste)
        less # Standard terminal pager

        # Rust/Go based replacements
        bat # Modern `cat` with syntax highlighting and git integration (Rust)
        bottom # System monitor `btm` / `top` alternative (Rust)
        delta # Syntax-highlighting pager for git diffs (Rust)
        # doggo # Modern DNS lookup client / `dig` alternative (Go)
        duf # Disk usage & free space table / `df` alternative (Go)
        dust # Visual disk usage tree / `du` alternative (Rust)
        eza # Feature-rich `ls` alternative with git status (Rust)
        fd # Fast, user-friendly `find` alternative (Rust)
        fzf # Command-line fuzzy finder (Go)
        # gping # Graphical ping over time (Rust)
        hyperfine # Command-line benchmarking tool (Rust)
        jless # Interactive JSON viewer and pager (Rust)
        # ouch # Painless archive compression & decompression (Rust)
        procs # Modern process viewer / `ps` alternative (Rust)
        ripgrep # Fast recursive search / `grep` alternative `rg` (Rust)
        sd # Intuitive find & replace / `sed` alternative (Rust)
        tealdeer # Fast `tldr` cheatsheets client (Rust)
        # xh # Friendly, fast HTTP client / `curl` alternative (Rust)
      ];

      shellAliases = {
        cat = "bat --paging=never";
        df = "duf";
        du = "dust";
        ls = "eza --group-directories-first";
        ll = "eza -l --group-directories-first --git";
        la = "eza -la --group-directories-first --git";
        tree = "eza -T";
        # top = "btm";
        xclip = "xclip -selection clipboard";
      };
    };
  };
}
