{ config, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
    inputs.home-manager.nixosModules.default
  ];

  boot.initrd.kernelModules = [ "amdgpu" ];

  fileSystems."/home/cameron/Games/Xodus Nexus" = {
    device = "/dev/disk/by-uuid/bc9b6869-e849-448c-b485-f76fd194b5f3";
    fsType = "ext4";
  };

  fileSystems."/home/cameron/Games/Consoles" = {
    device = "/dev/disk/by-uuid/c767a3f8-4882-4ecc-a39f-b823fcdae284";
    fsType = "ext4";
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    useGlobalPkgs = true;
    useUserPackages = true;
    users = {
      "cameron" = import ./home.nix;
    };
  };

  users.users = {
    cameron = {
      extraGroups = [ "wheel" ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE8cbBb7GXN0B8/9vWF/8vVm3wOeTL04LeZM/Z+x+3nz nix-server"
      ];
    };
  };

  networking.hostName = "workstation";
  networking.hostId = builtins.substring 0 8 (builtins.hashString "md5" config.networking.hostName);

  boot.supportedFilesystems = [ "zfs" ];
  boot.zfs.extraPools = [ "backup" ];
  services.zfs.autoScrub.enable = true;
  services.zfs.trim.enable = true;
  security.sudo.extraRules = [
    {
      users = [ "cameron" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/zfs list -H -o name backup/send/tank/pictures*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/zfs list -H -o name backup/send/apps/docker*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/zfs receive -uF -d backup/send";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  fileSystems."/srv/backup" = {
    device = "backup/send";
    fsType = "zfs";
    options = [ "nofail" ];
  };

  services.tailscale = {
    enable = true;
    extraUpFlags = [ "--accept-dns=false" ];
  };

  services.mullvad-vpn.enable = true;
  sshd.enable = true;
  desktop.enable = true;
  gaming.enable = true;
  performance.enable = true;
  security.clamav.enable = true;
  opencode.enable = true;
  # Enable local Ollama LLM server
  ollama.enable = true;

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.05";
  services.ratbagd.enable = true;
}
