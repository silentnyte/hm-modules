# hm-modules

[![built with nix](https://img.shields.io/static/v1?logo=nixos&logoColor=white&label=&message=Built%20with%20Nix&color=41439a)](https://builtwithnix.org)
[![CI](https://github.com/silentnyte/hm-modules/actions/workflows/ci.yaml/badge.svg)](https://github.com/silentnyte/hm-modules/actions/workflows/ci.yaml)
[![Renovate](https://img.shields.io/badge/renovate-enabled-brightgreen.svg)](https://renovatebot.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Reusable Home Manager modules in the `nix-platform` ecosystem. These modules configure user-level applications, interactive shells, development tools, and user services under the `hmModules.*` namespace.

See the [nix-platform README](https://github.com/silentnyte/nix-platform/blob/main/README.md) for overall architecture and [AGENTS.md §3](https://github.com/silentnyte/nix-platform/blob/main/AGENTS.md#3-module-isolation) for boundary rules.

---

## Repository Role & Relationships

- **Depends on**:
    - `nixpkgs` (stable NixOS and unstable channel).
    - [nvf](https://github.com/notashelf/nvf) (extensible Neovim configuration framework).
    - [quadlet-nix](https://github.com/SEIAROTg/quadlet-nix) (rootless Podman container support).
- **Depended on by**:
    - [nix-systems](https://github.com/silentnyte/nix-systems/blob/main/README.md) imports this repository as a flake input (`inputs.hm-modules.homeManagerModules.default`), shared across all user environments via `home-manager.sharedModules`.

---

## Available Modules (`modules/`)

All active modules are statically exported via `modules/default.nix` under the `hmModules.*` namespace. This list is kept in sync automatically by `/nix-platform-documenter`:

<!--
Documentation Policy:
Individual module README.md files and the module list below are generated automatically.
Never manually edit module READMEs — see AGENTS.md §6 and /nix-platform-documenter.
-->
<!-- BEGIN:AUTO_LIST -->
| Module | Namespace | Purpose & Scope |
| :--- | :--- | :--- |
| **[hmGit](modules/hmGit/README.md)** | `hmModules.hmGit` | Git version control system and user configuration. |
| **[hmNeoVim](modules/hmNeoVim/README.md)** | `hmModules.hmNeoVim` | Neovim text editor and configuration. |
| **[hmPodman](modules/hmPodman/README.md)** | `hmModules.hmPodman` | Rootless Podman user service, storage, Quadlet, and auto-pruning configuration. |
| **[hmShells](modules/hmShells/README.md)** | `hmModules.hmShells` | User shell environments (Bash, Fish, Zsh) and interactive CLI configurations. |
| **[hmTidy](modules/hmTidy/README.md)** | `hmModules.hmTidy` | Tidy periodic user maintenance and janitorial service. |
| **[hmVscodeServer](modules/hmVscodeServer/README.md)** | `hmModules.hmVscodeServer` | VSCode Server support. |

### Dormant & Reference Modules

- [`hmJava`](modules/hmJava/README.md): Java development kit (JDK) and runtime environment.
- `hmTemplate`: Canonical starter template for authoring new modules (validated in CI).
<!-- END:AUTO_LIST -->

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
