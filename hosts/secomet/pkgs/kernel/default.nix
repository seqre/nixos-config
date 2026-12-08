# The jg kernel (Jens Glathe's Snapdragon X tree), tag jg/ubuntu-qcom-x1e-7.3.3-jg-5 (branch jg/ubuntu-qcom-x1e-7.3.y).
# `config` is the tree's Ubuntu qcom-x1e flavour, exported with
#   `debian/scripts/misc/annotations -f debian.qcom-x1e/config/annotations --arch arm64 --flavour qcom-x1e --export`
# then `olddefconfig` (with pahole in PATH, as in the nixpkgs build, or BTF gets dropped) with:
#   LOCALVERSION="-jg-5-nixos", SECURITY_LOCKDOWN_LSM off (it forces MODULE_SIG on; not in LSM either),
#   MODULE_COMPRESS_ALL on (Ubuntu compresses modules in its packaging, nixpkgs relies on modules_install),
#   since jg-5 the Ubuntu config itself builds the boot-path platform drivers in (GCC, X1E pinctrl, interconnect, RPMh
#   regulators, SPMI, SMEM, QMP PHYs, DWC3, Type-C, ...) and defaults to schedutil, as we did by hand up to jg-1; a few
#   older-SoC clock/RPM drivers that our jg-1 config had at =y as a side effect stay =y,
#   CFG80211_CERTIFICATION_ONUS + ATH_REG_DYNAMIC_USER_REG_HINTS on (the other options ONUS exposes stay at their
#   defaults): ath12k's phy is self-managed and drops every user country hint without the latter, so
#   `cfg80211 ieee80211_regdom=PL` never reached the firmware and the radio stayed in the world regdom (00),
#   MODULE_SIG off, IMA_APPRAISE_MODSIG off, SYSTEM_REVOCATION_LIST off,
#   UBSAN off: nixpkgs builds from the source unpacked in $dev, and GCC applies no prefix map to the file names
#   UBSAN embeds, so Image and modules would reference $dev ("cycle detected ... output 'dev' from output 'out'",
#   +900 MB closure), and the initrd's nuke-refs then corrupts the zstd modules that contain the path as literal
#   bytes (raid6_pq, hence btrfs: root never ready).
# Nothing else differs, so drivers and DT behave as on Ubuntu.
{
  fetchFromGitHub,
  linuxManualConfig,
  ...
}:

linuxManualConfig {
  version = "7.3.3-jg-5";
  modDirVersion = "7.3.3-jg-5-nixos";

  src = fetchFromGitHub {
    owner = "jglathe";
    repo = "linux_ms_dev_kit";
    rev = "cc4450aa82ab3ea358b670f46bd245ff77376b97"; # tag jg/ubuntu-qcom-x1e-7.3.3-jg-5, 2026-11-30
    hash = "sha256-8qbQKy854WrVcbHcg9hInPLf+scqaRV77xXhoyYDG+c=";
  };

  configfile = ./config;

  # Passthru only (no rebuild). CONFIG_EFI_STUB=y; the systemd-boot module checks this attribute, which nixpkgs'
  # generic kernels declare but a manual config doesn't.
  features.efiBootStub = true;

  kernelPatches = [
    {
      # ~/acer-swift-retimer-fix: PS8830 reset is active-low (dock USB 3 + DP alt mode).
      name = "dts-acer-swift-14-retimer-reset-polarity";
      patch = ./0001-dts-acer-swift-14-retimer-reset-polarity.patch;
    }
    {
      # /usr/local/src/camss-x1p: qcom,x1p42100-camss (no VFE1, CSIPHY0/4 only).
      name = "media-camss-add-x1p42100-purwa";
      patch = ./0002-media-camss-add-x1p42100-purwa.patch;
    }
    {
      # The eDP bpp is picked from the link caps, which must be read first, or the panel runs at 6 bpc (banding).
      name = "drm-msm-dp-read-edp-link-caps-before-setting-mode";
      patch = ./0004-drm-msm-dp-read-edp-link-caps-before-setting-mode.patch;
    }
  ];
}
