# hm-modules/modules/hmHousekeeping/default.nix
{
  config,
  lib,
  pkgs,
  ...
}:
with lib; let
  cfg = config.hmModules.hmHousekeeping;

  deleteStaleStoreLinks = pkgs.writeShellApplication {
    name = "delete_stale_store_links";
    runtimeInputs = with pkgs; [coreutils fd bash];
    text = builtins.readFile ./delete_stale_links.sh;
  };
in {
  options.hmModules.hmHousekeeping = {
    enable = mkEnableOption "Housekeeping service to clean stale nix-store symlinks";

    time = mkOption {
      type = types.str;
      default = "02:30";
      description = "OnCalendar time for the daily housekeeping timer.";
    };
  };

  config = mkIf cfg.enable {
    home.packages = [deleteStaleStoreLinks];

    systemd.user = {
      timers."housekeeping" = {
        Timer = {
          OnCalendar = cfg.time;
          Persistent = true;
        };
        Install = {
          WantedBy = ["timers.target"];
        };
      };

      services."housekeeping" = {
        Service = {
          Type = "oneshot";
          ExecStart = "${lib.getExe deleteStaleStoreLinks} ${config.home.homeDirectory}";
        };
      };
    };
  };
}
