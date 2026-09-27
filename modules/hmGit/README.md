# hmGit Module

Deploys and configures the hmGit module.

## Overview

This module is configured using `hmModules.hmGit` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmGit = {
  enable = true;
  user = {
      # settings
    };
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `user` | `attribute set` | `{ email = "ci@example.com"; name = "ci"; uid = 1000; userName = "ci"; }` | Home Manager user record derived from system context |

