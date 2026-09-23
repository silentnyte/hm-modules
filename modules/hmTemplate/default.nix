# hm-modules/hm<Name>/default.nix
{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.hmModules.hmTemplate;
in {
  imports = [
    # Add imports here. Example:
    # ./some-file.nix
  ];

  options.hmModules.hmTemplate = {
    enable = mkEnableOption "<Short description of feature>";

    # Add typed options here. Example:
    # setting = mkOption {
    #   type = types.str;
    #   default = "value";
    #   description = "What this setting does.";
    # };
  };

  config = mkIf cfg.enable {
    # Home Manager settings: home.packages, programs.*, home.shellAliases, etc.
  };
}
