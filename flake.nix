{
  description = "NixOS for seqre's machines: secomet (Acer Swift Go 14 AI, Snapdragon X), secorbit (x86_64, NVIDIA), seculab (x86_64 homelab server)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence.url = "github:nix-community/impermanence";
    # seculab only. paperless-ngx in nixpkgs-unstable jumped to v3 which requires a manual intermediate migration
    # from v2.20.15 before upgrading. Pin to stable (v2.19.6, the version previously running) until that's done.
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
    # secomet only, temporary. LibreOffice from the nixpkgs revision before the 2026-12-07 update (26.8.0.3): Hydra
    # has no aarch64 build of 26.8.3.1 yet, and building it locally takes hours. Drop this input and the overlay in
    # hosts/secomet/default.nix once cache.nixos.org has it.
    nixpkgs-libreoffice.url = "github:NixOS/nixpkgs/d5cc6833999746cffdfe0598f7bc801a57b887a9";
    # secomet only. Acer's firmware (not redistributable) is git-ignored, so it can't come in through `self`. A path
    # input reads it from disk, pinned by hash in flake.lock: after changing the files, `sudo nix flake update
    # acer-firmware` (qcom-firmware-sync does this itself).
    acer-firmware = {
      url = "path:/etc/nixos/blobs/firmware";
      flake = false;
    };
    # secorbit only. Discord 1.0.171 dropped the legacy module loader that nixpkgs' package relies on, so it dies at
    # startup with "Cannot find module 'discord_desktop_core'". Hardcoded to the last nixos-unstable rev we had with
    # 1.0.168; drop this once nixpkgs fixes the package.
    nixpkgs-discord.url = "github:NixOS/nixpkgs/d5cc6833999746cffdfe0598f7bc801a57b887a9";
    # seculab only.
    eventually.url = "git+https://github.com/seqre/eventually.git?ref=main";
  };

  # Inputs are fetched only when used, so a host that doesn't use acer-firmware builds on a machine that doesn't
  # have it.
  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      # Every directory in hosts/ is a host: hosts/<name>/default.nix sets its own platform (nixpkgs.hostPlatform)
      # and imports the input modules and modules/ it uses. Modules get `inputs` and `self` as arguments.
      mkHost =
        name:
        lib.nixosSystem {
          specialArgs = { inherit inputs self; };
          modules = [
            ./modules/common.nix
            ./hosts/${name}
            { networking.hostName = name; }
          ];
        };
      hosts = lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts));
    in
    {
      # `sudo nixos-rebuild switch` picks the one named after the hostname.
      nixosConfigurations = lib.genAttrs hosts mkHost;

      # secomet's hardware packages, buildable on their own, e.g. `nix build .#kernel`.
      packages.aarch64-linux =
        let
          inherit (self.nixosConfigurations.secomet) pkgs;
          kernel = pkgs.callPackage ./hosts/secomet/pkgs/kernel { };
        in
        {
          inherit kernel;
          dtbs = pkgs.callPackage ./hosts/secomet/pkgs/dtb { inherit kernel; };
          ov05c10 = pkgs.callPackage ./hosts/secomet/pkgs/ov05c10 { inherit kernel; };
          acer-firmware = pkgs.callPackage ./hosts/secomet/pkgs/acer-firmware.nix { src = inputs.acer-firmware; };
          toplevel = self.nixosConfigurations.secomet.config.system.build.toplevel;
        };
    };
}
