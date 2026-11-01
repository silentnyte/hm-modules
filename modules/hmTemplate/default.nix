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
    # Provide a clear, meaningful description of the module (used in generated docs)
    enable = mkEnableOption "Clear, meaningful description of this feature or tool";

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
