{
  lib,
  config,
  hmUser,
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

    user = mkOption {
      type = types.attrs;
      default = hmUser;
      description = "Home Manager user record derived from system context";
    };
  };

  config.programs = mkIf cfg.enable {
    git = {
      enable = true;
      settings = {
        user.email = mkDefault (cfg.user.gitEmail or cfg.user.email);
        user.name = mkDefault cfg.user.userName;

        init.defaultBranch = "main";
        push.autoSetupRemote = true;
        pull.rebase = false;
      };
      signing = {
        key = mkDefault null;
        signByDefault = config.programs.git.signing.key != null;
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
      gitCredentialHelper.hosts = [
        "https://github.vodafone.com"
        "https://github.com"
      ];
    };

    bash.shellAliases = shellAliases;
    zsh.shellAliases = shellAliases;
    fish.shellAbbrs = shellAbbrs;
  };
}
