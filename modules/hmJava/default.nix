# > [!NOTE]
# > Unused module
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
    enable = mkEnableOption "Java development kit (JDK) and runtime environment";
  };

  config = mkIf cfg.enable {
    programs.java = {
      enable = true;
      package = jdk;
    };
  };
}
