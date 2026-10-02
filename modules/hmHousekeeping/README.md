# hmHousekeeping Module

Deploys and configures the hmHousekeeping module.

## Additional Instructions & Links

hm-modules/modules/hmHousekeeping/default.nix

## Overview

This module is configured using `hmModules.hmHousekeeping` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmHousekeeping = {
  enable = true;
  time = "02:30";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `time` | `str` | `"02:30"` | OnCalendar time for the daily housekeeping timer. |

