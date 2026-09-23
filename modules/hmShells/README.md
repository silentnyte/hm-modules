# hmShells Module

Deploys and configures the hmShells module.

## Overview

This module is configured using `hmModules.hmShells` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmShells = {
  enable = true;
};
```

