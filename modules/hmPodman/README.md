# hmPodman Module

Deploys and configures the hmPodman module.

## Overview

This module is configured using `hmModules.hmPodman` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmPodman = {
  enable = true;
  autoPrune = "weekly";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `autoPrune` | `null or one of "daily", "weekly"` | `"weekly"` | Schedule for periodically pruning unused Podman resources via hmTidy, or null to disable. |

