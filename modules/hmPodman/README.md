# hmPodman Module

Rootless Podman user service, storage, Quadlet, and auto-pruning configuration.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

```nix
hmModules.hmPodman = {
  enable = true;
  autoPrune = "weekly";
  enableQuadlet = false;
  enableService = true;
  enableWslSocket = false;
  storageDriver = "value";
  wslSocketPort = 2375;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `autoPrune` | `null or one of "daily", "weekly"` | `"weekly"` | Schedule for periodically pruning unused Podman resources via hmTidy, or null to disable. |
| `enableQuadlet` | `bool` | `false` | Enable Quadlet Nix user service generator for rootless containers. |
| `enableService` | `bool` | `true` | Enable Home Manager's services.podman user service (auto-disabled when nsModules.nsPodman is active on NixOS). |
| `enableWslSocket` | `bool` | `false` | Expose a Docker-compatible localhost TCP API socket for Windows/WSL integration. |
| `storageDriver` | `null or one of "overlay", "btrfs"` | `null` | The storage driver to use for rootless Podman. |
| `wslSocketPort` | `port` | `2375` | Localhost TCP port for the Podman API socket when enableWslSocket is enabled. |

