# hmGit Module

Git version control system and user configuration.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

```nix
hmModules.hmGit = {
  enable = true;
  email = "value";
  userName = "value";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `email` | `null or str` | `null` | Git user.email value. |
| `userName` | `null or str` | `null` | Git user.name value. |

