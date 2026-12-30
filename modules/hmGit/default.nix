{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.hmModules.hmGit;
  shellAbbrs = {
    gl = "git log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr)%C(bold blue)<%an>%Creset' --abbrev-commit";
    gco = "git checkout";
    gcb = "git checkout -b";
    gpl = "git pull";
    gp = "git push";
    gcm = {
      expansion = "git commit -m \"%\"";
      setCursor = true;
    };
    gcma = {
      expansion = "git commit --amend -m \"%\"";
      setCursor = true;
    };
    ga = "git add";
    gfa = "git fetch --all";
  };

  shellAliases =
    shellAbbrs
    // {
      gcm = ''git commit -m'';
      gcma = ''git commit --amend -m'';
    };
in {
  options.hmModules.hmGit = {
    enable = mkEnableOption "Git version control system and user configuration";

    userName = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Git user.name value.";
    };

    email = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Git user.email value.";
    };

    allowedSigners = mkOption {
      type = types.lines;
      default = "";
      description = "SSH public keys trusted when verifying signed commits and tags (ssh-keygen allowed signers format).";
    };
  };

  config.programs = mkIf cfg.enable {
    git = {
      enable = true;
      settings = {
        user.email = mkIf (cfg.email != null) (mkDefault cfg.email);
        user.name = mkIf (cfg.userName != null) (mkDefault cfg.userName);

        init.defaultBranch = "main";
        push.autoSetupRemote = true;
        pull.rebase = false;
      };
      signing = {
        allowedSigners = mkIf (cfg.allowedSigners != "") (mkDefault cfg.allowedSigners);
        format = mkDefault "ssh";
        key = mkDefault "~/.ssh/id_ed25519.pub";
        signByDefault = mkDefault (config.programs.git.signing.key != null);
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
      gitCredentialHelper.hosts = [
        "https://github.com"
      ];
    };

    bash.shellAliases = shellAliases;
    zsh.shellAliases = shellAliases;
    fish.shellAbbrs = shellAbbrs;
  };
}
