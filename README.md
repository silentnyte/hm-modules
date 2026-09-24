# hm-modules

Custom Home Manager modules for user-level configurations (shells, editors, git, vscode, etc.) in the `nix-platform` ecosystem.

See the [nix-platform README](../README.md) for how this fits into the overall system.

---

## Repository Role & Relationships

- **Depends on**:
  - `nixpkgs` and `nixpkgs-unstable`.
  - [nvf](https://github.com/notashelf/nvf) (for extensible, custom Neovim configurations).
  - [quadlet-nix](https://github.com/SEIAROTg/quadlet-nix) (for rootless Podman integration).
- **Depended on by**:
  - [nix-system-config](../nix-system-config/README.md) imports this repository as a flake input (`hm-modules`), registering it inside `home-manager.sharedModules` so that all NixOS users can configure user-level applications.

---

## Module Structure

Custom Home Manager modules are located under `modules/` and exported via `homeManagerModules.default`:

- **hmDbBackup**: Automated periodic database backup and retention for containerized databases (PostgreSQL, MariaDB, SQLite).
- **hmGit**: Configures git and aliases.
- **hmJava**: Sets up Java runtimes and environments.
- **hmNeoVim**: Custom Neovim configuration based on NVF.
- **hmPodman**: User-level Podman tool integration.
- **hmQuadletNix**: Declarative Home Manager wrapper around Quadlet-Nix.
- **hmShells**: Shell configurations (aliases, prompts, options).
- **hmVscodeServer**: Declarative user-level VS Code server setup.
- **hmTemplate**: A baseline template for writing new user-level modules.

---

## Usage

In your host or home configurations, enable these modules to configure user environments:

```nix
{
  hmModules = lib.myLib.enableModules [
    "hmNeoVim"
    "hmShells"
  ];
}
```
Each module is disabled by default and exposes options to customize behavior (see `modules/<name>/default.nix`).
