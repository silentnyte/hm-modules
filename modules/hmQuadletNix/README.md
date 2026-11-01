# hmQuadletNix Module

Quadlet Nix user service generator and storage driver integration.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

```nix
hmModules.hmQuadletNix = {
  enable = true;
  storageDriver = "value";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `storageDriver` | `null or one of "overlay", "btrfs"` | `null` | The storage driver to use for rootless Podman. |

