# NOTE: Unused module
{
  lib,
  pkgs,
  config,
  ...
}:
with lib; let
  cfg = config.hmModules.hmJava;
  inherit (pkgs) jdk;
in {
  options.hmModules.hmJava = {
    enable = mkEnableOption "Java";
  };

  config = mkIf cfg.enable {
    programs.java = {
      enable = true;
      package = jdk;
    };
  };
}
