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
  wslSocketPort = 2375;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `autoPrune` | `null or one of "daily", "weekly"` | `"weekly"` | Schedule for periodically pruning unused Podman resources via hmTidy, or null to disable. |
| `enableQuadlet` | `bool` | `false` | Enable Quadlet Nix user service generator for rootless containers. |
| `enableService` | `bool` | `true` | Enable Home Manager's services.podman user service (disable when a host-level Podman module manages user units). |
| `enableWslSocket` | `bool` | `false` | Expose an unauthenticated Docker-compatible localhost TCP API socket for Windows/WSL integration (prefer SSH/UNIX socket forwarding). |
| `wslSocketPort` | `port` | `2375` | Localhost TCP port for the Podman API socket when enableWslSocket is enabled. |

