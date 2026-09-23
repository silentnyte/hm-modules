# hmTemplate Module

Deploys and configures the hmTemplate module.

## Additional Instructions & Links

hm-modules/hm<Name>/default.nix

## Overview

This module is configured using `hmModules.hmTemplate` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/home-<user>.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
hmModules.hmTemplate = {
  enable = true;
  setting = "value";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `setting` | `str` | `"value"` | What this setting does. |

