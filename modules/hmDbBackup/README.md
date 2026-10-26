# hmDbBackup Module

Deploys and configures the hmDbBackup module.

## Overview

This module is configured using `hmModules.hmDbBackup` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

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

