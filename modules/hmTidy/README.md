# hmTidy Module

Deploys and configures the hmTidy module.

## Additional Instructions & Links

hm-modules/modules/hmTidy/default.nix

## Overview

This module is configured using `hmModules.hmTidy` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmTidy = {
  enable = true;
  dailyTime = "04:00";
  jobs = {
    "entry-name" = {
      command = "value";
      description = "‹name›";
      enable = true;
      schedule = "daily";
    };
  };
  weeklyTime = "Sun 04:30";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `dailyTime` | `str` | `"04:00"` | Systemd OnCalendar schedule for daily maintenance. |
| `jobs` | `attrsOf submodule` | `{ }` | Extensible set of periodic maintenance tasks registered by modules. |
| `jobs.<name>.command` | `str` | `None` | Shell command or executable script to run. |
| `jobs.<name>.description` | `str` | `"‹name›"` | Human-readable description of the maintenance task. |
| `jobs.<name>.enable` | `bool` | `true` | Whether this tidy job is enabled. |
| `jobs.<name>.schedule` | `one of "daily", "weekly"` | `"daily"` | Which maintenance window to run this job in. |
| `weeklyTime` | `str` | `"Sun 04:30"` | Systemd OnCalendar schedule for weekly maintenance. |

