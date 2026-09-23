# hmQuadletNix Module

Deploys and configures the hmQuadletNix module.

## Overview

This module is configured using `hmModules.hmQuadletNix` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmQuadletNix = {
  enable = true;
  storageDriver = "overlay";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `storageDriver` | `nullOr (enum ["overlay" "btrfs"])` | `null` | The storage driver to use for rootless Podman. |

