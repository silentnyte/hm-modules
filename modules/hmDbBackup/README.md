# hmDbBackup Module

Deploys and configures the hmDbBackup module.

## Overview

This module is configured using `hmModules.hmDbBackup` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmDbBackup = {
  enable = true;
};
```

