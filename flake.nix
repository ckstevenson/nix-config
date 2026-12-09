{
  description = "Cameron's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland.url = "github:hyprwm/Hyprland";

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-colors.url = "github:misterio77/nix-colors";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = { nixpkgs, ... }@inputs: {
    devShells.aarch64-darwin.default =
      let
        pkgs = nixpkgs.legacyPackages.aarch64-darwin;
      in
      pkgs.mkShell {
        packages = with pkgs; [
          age
          curl
          jq
          opentofu
          rbw
          sops
          tailscale
        ];

        shellHook = ''
          if ! TAILSCALE_OAUTH_CLIENT_ID="$(rbw get --field username 'Tailscale Tofu Client')"; then
            echo "Unable to read Bitwarden entry: Tailscale Tofu Client" >&2
            return 1
          fi
          if ! TAILSCALE_OAUTH_CLIENT_SECRET="$(rbw get 'Tailscale Tofu Client')"; then
            echo "Unable to read Bitwarden secret: Tailscale Tofu Client" >&2
            return 1
          fi
          export TAILSCALE_OAUTH_CLIENT_ID TAILSCALE_OAUTH_CLIENT_SECRET
          export TAILSCALE_TAILNET="tail4e22c.ts.net"
          export TAILSCALE_TOFU_ROOT="$PWD/infrastructure/tailscale"
          echo "Tailscale OpenTofu environment loaded for $TAILSCALE_TAILNET"
        '';
      };

    nixosConfigurations = {
      workstation = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/workstation/configuration.nix
          inputs.home-manager.nixosModules.default
        ];
      };
      ideapad = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/ideapad/configuration.nix
          inputs.home-manager.nixosModules.default
        ];
      };
      nix-server = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/nix-server/configuration.nix
          inputs.home-manager.nixosModules.default
        ];
      };
    };
  };
}
