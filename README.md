# hm-modules

Reusable Home Manager modules in the `nix-platform` ecosystem. These modules configure user-level applications, interactive shells, development tools, and user services under the `hmModules.*` namespace.

See the [nix-platform README](../README.md) for overall architecture and [.agents/rules/module-isolation.md](../.agents/rules/module-isolation.md) for boundary rules.

---

## Repository Role & Relationships

- **Depends on**:
  - `nixpkgs` (stable NixOS 25.11 and unstable channel).
  - [nvf](https://github.com/notashelf/nvf) (extensible Neovim configuration framework).
  - [quadlet-nix](https://github.com/SEIAROTg/quadlet-nix) (rootless Podman container support).
- **Depended on by**:
  - [nix-system-config](../nix-system-config/README.md) imports this repository as a flake input (`inputs.hm-modules.homeManagerModules.default`), shared across all user environments via `home-manager.sharedModules`.

---

## Available Modules (`modules/`)

All active modules are statically exported via `modules/default.nix` under the `hmModules.*` namespace:

| Module | Namespace | Purpose & Scope |
| :--- | :--- | :--- |
| **hmGit** | `hmModules.hmGit` | Git version control settings, user credentials, and interactive aliases. |
| **hmNeoVim** | `hmModules.hmNeoVim` | Custom Neovim editor configuration driven by the NVF framework. |
| **hmPodman** | `hmModules.hmPodman` | User-space Podman CLI tools, configuration files, and socket settings. |
| **hmQuadletNix** | `hmModules.hmQuadletNix` | Home Manager integration layer for declarative Quadlet container generation. |
| **hmShells** | `hmModules.hmShells` | Fish interactive shell configuration, aliases, and modern CLI tools (`rg`, `fd`, `bat`, `eza`). |
| **hmTidy** | `hmModules.hmTidy` | Enforces XDG base directory hygiene and purges legacy dotfiles from `$HOME`. |
| **hmVscodeServer** | `hmModules.hmVscodeServer` | User-space VS Code remote server setup. |

### Dormant & Reference Modules
- **`hmDbBackup`**: Automated scheduled database backup runner for containerized databases.
- **`hmJava`**: Java runtime environment and SDK manager.
- **`hmTemplate`**: Canonical starter template for authoring new Home Manager modules.

---

## Usage

Enable and configure modules directly within a user's `home-<user>.nix`:

```nix
{
  # Enable user environment modules
  hmModules.hmGit.enable = true;
  hmModules.hmShells.enable = true;
  hmModules.hmNeoVim.enable = true;
  hmModules.hmTidy.enable = true;
}
```

Every module exposes typed options documented in its respective directory.

---

## Documentation Policy

Individual module `README.md` files are generated automatically. **Never manually edit module READMEs**. Run the documenter tool when adding or modifying options:
```fish
python3 /persist/storage/nix-platform/.agents/skills/nix-platform-documenter/scripts/generate_readmes.py hm-modules [module_name ...]
```
For complete documentation rules, see [.agents/rules/documentation.md](../.agents/rules/documentation.md).
