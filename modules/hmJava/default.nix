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
    programs = {
      java = {
        enable = true;
        package = jdk;
      };

      vscode.profiles.default = {
        extensions = with pkgs.vscode-marketplace;
        with pkgs.vscode-marketplace-release; [
          vscjava.vscode-java-pack
        ];
        userSettings = {
          "java.jdt.ls.java.home" = jdk.home;
          "java.import.gradle.java.home" = jdk.home;
          "[java]" = {
            "editor.defaultFormatter" = "redhat.java";
          };
        };
      };
    };
  };
}
