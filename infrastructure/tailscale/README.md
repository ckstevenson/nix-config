# Tailscale OpenTofu

This root manages tailnet control-plane objects for the private-service migration.

## Authentication

Enter the development shell from repository root. Its shell hook reads the
`Tailscale Tofu Client` Bitwarden entry with `rbw` and exports credentials
without writing them to disk:

```bash
nix develop
```

The entry username is used as OAuth client ID, password as OAuth client secret,
and tailnet is `tail4e22c.ts.net`. For non-interactive use, set credentials
outside the repository instead:

```bash
export TAILSCALE_OAUTH_CLIENT_ID='...'
export TAILSCALE_OAUTH_CLIENT_SECRET='...'
export TAILSCALE_TAILNET='...'
```

Use a narrowly scoped Tailscale OAuth client. Do not put credentials in `.tfvars`, state committed to Git, or SOPS plaintext.

## First plan

From this directory:

```bash
tofu init
tofu import tailscale_tailnet_settings.this tailnet_settings
tofu plan
```

Review the plan before any apply. The tailnet settings import is required because the resource manages existing settings. `tailscale_acl` is intentionally not present yet: that resource replaces the complete tailnet policy and requires an exported, reviewed policy before management is added.

The dashboard Service is the Homer pilot. Creating it does not configure a node-side Serve listener. NixOS Serve remains a separate, later change; Traefik stays active during the pilot.
