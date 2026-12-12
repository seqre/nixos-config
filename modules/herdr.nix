# Herdr (https://herdr.dev): herdr-core (`hc`) runs terminals and coding agents and keeps them alive; the Herdr app
# (seqre.herdr.app.enable) is a GUI on top of it. Imported by every host, all connected to each other.
#
# Machines talk over plain OpenSSH, here over the tailnet: on a host, `hc machine add <host> --name <name>` (or the
# app's Settings > Machines) runs `ssh <host> hc connect`. No ports, accounts or relay. That needs `hc` on the PATH of a
# non-interactive ssh, hence systemPackages rather than Home Manager. The machine list itself is imperative state
# in ~/.local/state/herdr-core/ (undocumented format). Never pass `--install` to `hc machine add` and don't let it copy
# a core over: every host gets the same nixpkgs herdr-core from flake.lock.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.seqre.herdr;
in
{
  options.seqre.herdr.app.enable = lib.mkEnableOption "the Herdr desktop app (herdr-desktop, `herdr-app`)";

  config = {
    environment.systemPackages = [
      pkgs.herdr-core
    ]
    ++ lib.optional cfg.app.enable pkgs.herdr-desktop;

    # Keep core, and the agents in it, running with nobody logged in. hc tries `loginctl enable-linger` itself, but
    # that file isn't persisted on every host (secorbit), so it's declared. A host can opt out (secomet).
    users.users.seqre.linger = lib.mkDefault true;

    # seqre's keys on both laptops and the phone, so each can reach every host. Added to ~/.ssh/authorized_keys, which
    # stays in use.
    users.users.seqre.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDis841kCcBUPJDPv+P1t2yfyUfHPUrqRCMS6S3vH041 seqre@secomet"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJvDN5gnhpiV2VVo+XB1VFXhVeCpaDuX/NOnQ4xFzhD0 seqre@secorbit"
      # The Herdr phone app, which reaches herdr-core over SSH too.
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBhYkq/0dzVjvP4XSKeFiXh8akiuquhkExatZeFu7Hkj herdr-mobile"
    ];
  };
}
