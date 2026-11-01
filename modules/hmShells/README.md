# hmShells Module

User shell environments (Bash, Fish, Zsh) and interactive CLI configurations.

## Example Configuration

*File: `systems/<host>/home-<user>.nix`*

```nix
hmModules.hmShells = {
  enable = true;
};
```

