# hmDbBackup Module

Automated container DB export hooks before backup runs.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

```nix
hmModules.hmDbBackup = {
  enable = true;
  dumpDir = "/tmp/backup/dumps";
  filePrefix = "hm";
  retentionDays = 7;
  startAt = "02:00:00";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `dumpDir` | `str` | `"/tmp/backup/dumps"` | Directory where database dumps are stored. |
| `filePrefix` | `str` | `"hm"` | File prefix for database dumps to avoid collisions with other backup tools. |
| `retentionDays` | `signed integer` | `7` | Number of days to retain database dumps. |
| `startAt` | `str` | `"02:00:00"` | Systemd OnCalendar expression for database dumps. |

