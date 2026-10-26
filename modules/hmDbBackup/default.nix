{
  config,
  lib,
  pkgs,
  systemInfo,
  ...
}:
with lib; let
  cfg = config.hmModules.hmDbBackup;
  containers = config.virtualisation.quadlet.containers or {};

  enabledBackups = filterAttrs (_: c: c.backup-ext.enable or false) containers;

  postgresContainers =
    enabledBackups
    |> filterAttrs (_name: c: c.backup-ext.type == "postgres")
    |> mapAttrsToList (name: c: {
      inherit name;
      inherit (c.backup-ext) user;
    });

  sqliteDatabases =
    enabledBackups
    |> filterAttrs (_name: c: c.backup-ext.type == "sqlite")
    |> mapAttrsToList (
      name: c:
        map (path: {
          inherit name path;
        })
        c.backup-ext.paths
    )
    |> concatLists;

  dumpScript = pkgs.writeShellScript "dump-databases" ''
    set -euo pipefail
    mkdir -p "${cfg.dumpDir}"
    export PATH="${makeBinPath [pkgs.podman pkgs.sqlite pkgs.gzip pkgs.gnugrep pkgs.coreutils pkgs.findutils]}:$PATH"

    echo "Starting automated container database dumps..."

    ${concatMapStringsSep "\n" (pg: ''
        if podman ps --format '{{.Names}}' 2>/dev/null | grep -qw "${pg.name}"; then
          echo "Dumping PostgreSQL container: ${pg.name}..."
          podman exec "${pg.name}" pg_dumpall -U "${pg.user}" | gzip -9 > "${cfg.dumpDir}/${cfg.filePrefix}_postgres_${pg.name}_$(date +%F).sql.gz"
        else
          echo "-> ${pg.name} not running, skipping."
        fi
      '')
      postgresContainers}

    ${concatMapStringsSep "\n" (db: ''
        for f in ${db.path}; do
          if [ -f "$f" ]; then
            echo "Dumping SQLite database: $f..."
            sqlite3 -cmd ".timeout 10000" "$f" ".backup '${cfg.dumpDir}/${cfg.filePrefix}_sqlite_${db.name}_$(basename "$f")_$(date +%F).sqlite3'"
          fi
        done
      '')
      sqliteDatabases}

    echo "Purging '${cfg.filePrefix}_*' dumps older than ${toString cfg.retentionDays} days..."
    if [ -d "${cfg.dumpDir}" ]; then
      find "${cfg.dumpDir}" -name "${cfg.filePrefix}_*" -type f -mtime +${toString cfg.retentionDays} -delete
    fi
    echo "Done: All container database dumps complete."
  '';
in {
  options.hmModules.hmDbBackup = {
    enable = mkEnableOption "Automated container DB export hooks before backup runs";

    dumpDir = mkOption {
      type = types.str;
      default = "${systemInfo.persistBackupDir}/dumps";
      description = "Directory where database dumps are stored.";
    };

    filePrefix = mkOption {
      type = types.str;
      default = "hm";
      description = "File prefix for database dumps to avoid collisions with other backup tools.";
    };

    retentionDays = mkOption {
      type = types.int;
      default = 7;
      description = "Number of days to retain database dumps.";
    };

    startAt = mkOption {
      type = types.str;
      default = "02:00:00";
      description = "Systemd OnCalendar expression for database dumps.";
    };
  };

  config = mkIf cfg.enable {
    systemd.user.services.backup-db-exports = {
      Unit = {
        Description = "Dump container databases from state storage into backup exports";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${dumpScript}";
      };
    };

    systemd.user.timers.backup-db-exports = {
      Unit = {
        Description = "Run DB export dumps on schedule";
      };
      Timer = {
        OnCalendar = cfg.startAt;
        Persistent = true;
      };
      Install = {
        WantedBy = ["timers.target"];
      };
    };
  };
}
