# hmPodman Module

Rootless Podman user service and auto-pruning configuration.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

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

