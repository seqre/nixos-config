# x86_64 homelab server (Intel i5-10500). Hosts the homelab stack; see homelab/.
{ pkgs, ... }:

let
  mainUuid = "8c3b3e8b-dc29-4ba2-991f-ebad5adc811e"; # nvme0n1p2
  dataUuid = "207b588e-a229-45d8-870b-bda7e57ab2d9"; # nvme1n1p1
  espUuid  = "E7B3-3450";                             # nvme0n1p1
  btrfsMain = subvol: extra: {
    device = "/dev/disk/by-uuid/${mainUuid}";
    fsType = "btrfs";
    options = [ "subvol=${subvol}" "compress=zstd" ] ++ extra;
  };
in
{
  imports = [
    ./hardware.nix
    ./homelab/homelab.nix
    # herdr-core only (no app): the always-on machine the laptops' Herdr apps run agents on.
    ../../modules/herdr.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems = {
    "/"     = btrfsMain "root" [];
    "/home" = btrfsMain "home" [];
    "/nix"  = btrfsMain "nix"  [ "noatime" ];
    "/swap" = btrfsMain "swap" [ "noatime" ];
    "/data" = {
      device = "/dev/disk/by-uuid/${dataUuid}";
      fsType = "btrfs";
      options = [ "subvol=data" "compress=zstd" ];
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/${espUuid}";
      fsType = "vfat";
      options = [ "fmask=0022" "dmask=0022" ];
    };
  };

  swapDevices = [ { device = "/swap/swapfile"; } ];

  networking.useDHCP = false;
  networking.interfaces.eno1.ipv4.addresses = [
    { address = "192.168.0.100"; prefixLength = 24; }
  ];
  networking.defaultGateway = "192.168.0.1";
  networking.nameservers = [ "1.1.1.1" ];
  networking.hosts = {
    "127.0.0.1"     = [ "lab.seqre.dev" ];
    "192.168.0.100" = [ "lab.seqre.dev" ];
  };

  users.users.seqre = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  # seqre runs sudo without a password here (other wheel members still need one).
  security.sudo.extraRules = [
    {
      users = [ "seqre" ];
      commands = [ { command = "ALL"; options = [ "NOPASSWD" ]; } ];
    }
  ];

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    claude-code
    curl
    git
    gnupg
    pinentry-curses
    htop
    just
    mosh
    ranger
    tmux
    tree
    vim
    wakeonlan
    wget
    zellij
  ];

  services.openssh = {
    enable = true;
    # Keys only (seqre's laptop keys come from modules/herdr.nix), as on secomet and secorbit.
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # Signed commits in /etc/nixos as root (git's safe.directory for it is in modules/common.nix).
  programs.git = {
    enable = true;
    config = {
      commit.gpgsign = true;
      user.signingKey = "20DB66242E69063755614669513C70F034068120";
    };
  };

  virtualisation.containers.enable = true;
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  system.stateVersion = "25.05";
}
