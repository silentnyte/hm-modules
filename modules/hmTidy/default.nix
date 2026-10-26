# hm-modules/modules/hmTidy/default.nix
{
  config,
  lib,
  pkgs,
  ...
}:
with lib; let
  cfg = config.hmModules.hmTidy;

  deleteStaleStoreLinks = pkgs.writeShellApplication {
    name = "delete_stale_store_links";
    runtimeInputs = with pkgs; [coreutils fd bash];
    text = builtins.readFile ./delete_stale_links.sh;
  };

  dailyJobs = filterAttrs (_: job: job.enable && job.schedule == "daily") cfg.jobs;
  weeklyJobs = filterAttrs (_: job: job.enable && job.schedule == "weekly") cfg.jobs;

  mkRunner = name: jobsMap:
    pkgs.writeShellScript "tidy-${name}-runner" ''
      set +e
      echo "=== [Tidy] Starting ${name} maintenance ==="
      EXIT_CODE=0
      ${
        jobsMap
        |> mapAttrsToList (jobName: job: ''
          echo "--- [Tidy] Starting: ${jobName} (${job.description}) ---"
          (${job.command})
          STATUS=$?
          if [ $STATUS -ne 0 ]; then
            echo "Error: [Tidy] Job '${jobName}' failed with exit code $STATUS" >&2
            EXIT_CODE=1
          else
            echo "Success: [Tidy] Job '${jobName}' finished."
          fi
        '')
        |> concatStringsSep "\n"
      }
      echo "=== [Tidy] Finished ${name} maintenance ==="
      exit $EXIT_CODE
    '';
in {
  options.hmModules = {
    hmTidy = {
      enable = mkEnableOption "Tidy periodic user maintenance and janitorial service";

      dailyTime = mkOption {
        type = types.str;
        default = "04:00";
        description = "Systemd OnCalendar schedule for daily maintenance.";
      };

      weeklyTime = mkOption {
        type = types.str;
        default = "Sun 04:30";
        description = "Systemd OnCalendar schedule for weekly maintenance.";
      };

      jobs = mkOption {
        type = types.attrsOf (
          types.submodule ({name, ...}: {
            options = {
              enable = mkOption {
                type = types.bool;
                default = true;
                description = "Whether this tidy job is enabled.";
              };

              description = mkOption {
                type = types.str;
                default = name;
                description = "Human-readable description of the maintenance task.";
              };

              schedule = mkOption {
                type = types.enum ["daily" "weekly"];
                default = "daily";
                description = "Which maintenance window to run this job in.";
              };

              command = mkOption {
                type = types.str;
                description = "Shell command or executable script to run.";
              };
            };
          })
        );
        default = {};
        description = "Extensible set of periodic maintenance tasks registered by modules.";
      };
    };
  };

  config = mkIf cfg.enable {
    home.packages = [deleteStaleStoreLinks];

    # Default built-in tidy job
    hmModules.hmTidy.jobs.stale-store-links = {
      description = "Clean broken symlinks pointing to /nix/store in home directory";
      schedule = "daily";
      command = "${lib.getExe deleteStaleStoreLinks} ${config.home.homeDirectory}";
    };

    systemd.user = {
      timers =
        optionalAttrs (dailyJobs != {}) {
          "tidy-daily" = {
            Timer = {
              OnCalendar = cfg.dailyTime;
              Persistent = true;
            };
            Install.WantedBy = ["timers.target"];
          };
        }
        // optionalAttrs (weeklyJobs != {}) {
          "tidy-weekly" = {
            Timer = {
              OnCalendar = cfg.weeklyTime;
              Persistent = true;
            };
            Install.WantedBy = ["timers.target"];
          };
        };

      services =
        optionalAttrs (dailyJobs != {}) {
          "tidy-daily" = {
            Service = {
              Type = "oneshot";
              ExecStart = "${mkRunner "daily" dailyJobs}";
            };
          };
        }
        // optionalAttrs (weeklyJobs != {}) {
          "tidy-weekly" = {
            Service = {
              Type = "oneshot";
              ExecStart = "${mkRunner "weekly" weeklyJobs}";
            };
          };
        };
    };
  };
}
