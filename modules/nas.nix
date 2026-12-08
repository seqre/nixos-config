# Homelab NAS: seculab's NFS export /export/nas at /mnt/nas, reached over Tailscale (100.64.0.1), so it works on any
# network. seculab exports it to the LAN, WireGuard and the tailnet (100.64.0.0/10).
#
# Not mounted at boot: a systemd automount mounts it on first access and unmounts it after 10 idle minutes. If
# seculab can't be reached, a new access fails after the mount timeout. The mount is `hard`: if seculab drops while
# the share is mounted, every access to /mnt/nas blocks until it's back, and only SIGKILL interrupts it (the kernel
# ignores `intr`). `umount -f -l /mnt/nas` detaches it. /mnt/nas lives on the ephemeral root; systemd creates it on
# every boot.
#
# Not shown through x-gvfs-show: gvfs ignores the autofs mount, so it would offer the share as an unmounted volume,
# and clicking it runs mount(8) as the user, which fails without the `user` option. A Files bookmark to /mnt/nas
# works: opening it triggers the automount.
{
  # nfs-utils (mount.nfs, showmount, nfsstat), rpcbind and rpc.statd (NFSv3 locking). The NFS fileSystems entry below
  # implies this too; explicit so `mount -t nfs` keeps working for other shares.
  boot.supportedFilesystems.nfs = true;

  fileSystems."/mnt/nas" = {
    # NFSv4 only. The server exports /export as the v4 root (fsid=0), so /export/nas is /nas here; asking for
    # /export/nas fails over v4 and mount.nfs falls back to v3, which needs rpc.statd and lock callbacks through the
    # firewall. The server squashes every user to its `nfs` user (uid/gid 990), so files show as owned by 990.
    device = "100.64.0.1:/nas";
    fsType = "nfs4";
    options = [
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=10min"
      # Requires= and After= on tailscaled; tailscale0 carries the traffic.
      "x-systemd.requires=tailscaled.service"
      # mount.nfs would keep retrying an unreachable server for 2 minutes. 15 s leaves room for Wi-Fi to reconnect
      # after resume.
      "x-systemd.mount-timeout=15s"
    ];
  };

  # Everything on the share is owned by uid 990 (see above), so git refuses repos there as "dubious ownership". The
  # trailing /* (git >= 2.46) trusts every repo below /mnt/nas. A list, so it adds its own [safe] section to
  # /etc/gitconfig instead of clashing with the safe.directory set in common.nix.
  programs.git.config = [ { safe.directory = "/mnt/nas/*"; } ];
}
