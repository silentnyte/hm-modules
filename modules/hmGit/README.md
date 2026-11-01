# hmGit Module

Git version control system and user configuration.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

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

