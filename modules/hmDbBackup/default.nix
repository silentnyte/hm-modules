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

  # Find all containers that declare one or more backupDatabases
  dbContainers = filterAttrs (_: c: (c.backupDatabases or []) != []) containers;

  # Dynamically generate pre-backup dump shell commands for each container & DB
  generateDbDump = containerName: containerCfg: let
    dumps =
      map (db: let
        appName = db.name;
        dbUser =
          if db.user != null
          then db.user
          else "postgres";
        dbPath =
          if db.path != null
          then db.path
          else "/data/db.sqlite3";
        targetDir = "${systemInfo.persistBackupDir}/dumps/${appName}";
      in ''
        mkdir -p "${targetDir}"
        if podman ps -q --filter name=${containerName} > /dev/null 2>&1 && \
           [ -n "$(podman ps -q --filter name=${containerName})" ]; then
          echo "Dumping database for ${containerName} (${db.type})..."
          ${
          if db.type == "postgresql"
          then ''
            podman exec ${containerName} pg_dumpall -U ${dbUser} | gzip > "${targetDir}/${appName}_$(date +%F).sql.gz"
          ''
          else if db.type == "sqlite"
          then ''
            podman exec ${containerName} sqlite3 ${dbPath} ".backup '/tmp/${appName}_backup.sqlite3'" 2>/dev/null || true
            podman cp "${containerName}:/tmp/${appName}_backup.sqlite3" "${targetDir}/${appName}_$(date +%F).sqlite3" 2>/dev/null || true
          ''
          else if db.type == "mysql" || db.type == "mariadb"
          then ''
            podman exec ${containerName} mysqldump --all-databases | gzip > "${targetDir}/${appName}_$(date +%F).sql.gz"
          ''
          else if db.type == "custom" && db.customCommand != null
          then ''
            ${db.customCommand}
          ''
          else ''
            echo "No dump handler for database type ${db.type} on ${containerName}"
          ''
        }
          echo "Done: ${containerName} backup complete."
        else
          echo "-> ${containerName} not running, skipping."
        fi
      '')
      containerCfg.backupDatabases;
  in
    concatStringsSep "\n" dumps;

  dynamicDumpCommands = concatStringsSep "\n\n" (mapAttrsToList generateDbDump dbContainers);

  dumpScript = pkgs.writeShellScript "dump-databases" ''
    set -euo pipefail
    export PATH="${makeBinPath [pkgs.podman pkgs.coreutils pkgs.gzip]}:$PATH"

    echo "Starting automated container database dumps..."
    ${dynamicDumpCommands}

    echo "Purging old dumps..."
    if [ -d "${systemInfo.persistBackupDir}/dumps" ]; then
      find "${systemInfo.persistBackupDir}/dumps" -type f -mtime +7 -delete
    fi
    echo "Done: All container database dumps complete."
  '';
in {
  options.hmModules.hmDbBackup = {
    enable = mkEnableOption "Automated container DB export hooks before backup runs";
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
        Description = "Run DB export dumps daily at 02:00";
      };
      Timer = {
        OnCalendar = "02:00:00";
        Persistent = true;
      };
      Install = {
        WantedBy = ["timers.target"];
      };
    };
  };
}
