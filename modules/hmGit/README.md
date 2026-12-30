# hmGit Module

Git version control system and user configuration.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

```nix
hmModules.hmGit = {
  enable = true;
  allowedSigners = "";
  email = "value";
  userName = "value";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `allowedSigners` | `strs concatenated with "\n"` | `""` | SSH public keys trusted when verifying signed commits and tags (ssh-keygen allowed signers format). |
| `email` | `null or str` | `null` | Git user.email value. |
| `userName` | `null or str` | `null` | Git user.name value. |

