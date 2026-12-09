terraform {
  required_providers {
    tailscale = {
      source  = "tailscale/tailscale"
      version = "0.29.2"
    }
  }
}

provider "tailscale" {
  # Set TAILSCALE_OAUTH_CLIENT_ID and TAILSCALE_OAUTH_CLIENT_SECRET
  # outside OpenTofu. TAILSCALE_TAILNET is optional when credentials
  # belong to only one tailnet.
}

resource "tailscale_tailnet_settings" "this" {
  # Import before planning. This prevents an accidental recreation of
  # existing tailnet settings.
  https_enabled = var.https_enabled

  lifecycle {
    prevent_destroy = true
  }
}

resource "tailscale_service" "dashboard" {
  name    = var.dashboard_service_name
  comment = "Homer dashboard served by nix-server"
  ports   = ["tcp:443"]
  tags    = var.dashboard_service_tags
}

variable "https_enabled" {
  description = "Whether Tailscale HTTPS certificate provisioning is enabled."
  type        = bool
  default     = true
}

variable "dashboard_service_name" {
  description = "Tailscale Service name for the Homer pilot."
  type        = string
  default     = "svc:dashboard"

  validation {
    condition     = startswith(var.dashboard_service_name, "svc:")
    error_message = "dashboard_service_name must start with svc:."
  }
}

variable "dashboard_service_tags" {
  description = "ACL tags assigned to the dashboard Service."
  type        = set(string)
  default     = []
}

output "dashboard_service_addresses" {
  description = "Stable Tailscale Service addresses after apply."
  value       = tailscale_service.dashboard.addrs
}
