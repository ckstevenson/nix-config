# Quick Start & Testing

Essential commands for testing and deploying configurations.

Prerequisites

- Nix with flakes enabled
- SOPS/age for secrets if needed

Deploy (NixOS)

```bash
git clone https://github.com/ckstevenson/nix-config.git
cd nix-config
sudo nixos-rebuild switch --flake .#<hostname>
```

Test without switching

```bash
nixos-rebuild build --flake .#<hostname>
```

Build Nix server from a GitHub branch

Use `build` to evaluate and build the configuration without activating it:

```bash
nixos-rebuild build \
  --refresh \
  --flake github:ckstevenson/nix-config/feature/nix-server#nix-server
```

Preview activation changes without switching:

```bash
sudo nixos-rebuild dry-activate \
  --refresh \
  --flake github:ckstevenson/nix-config/feature/nix-server#nix-server
```

Apply the configuration after reviewing the changes:

```bash
sudo nixos-rebuild switch \
  --refresh \
  --flake github:ckstevenson/nix-config/feature/nix-server#nix-server
```

`--refresh` fetches the latest revision from the GitHub branch. `dry-activate` reports service, unit, and file changes without modifying the running system.

Common checks

- Update flake inputs: `nix flake update`
- Validate flakes: `nix flake check --show-trace`
- Format Nix files: `nixpkgs-fmt <file.nix>`
