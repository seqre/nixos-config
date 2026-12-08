# Built-in OV05C10 camera userspace (see ~/ISSUES.md, "Built-in camera"). The kernel side (CAMSS patch, ov05c10
# module, DT overlay, cma=256M) is in sfg14-hardware.nix.
#
# libcamera: stock nixpkgs. Since 0.8.0 its soft ISP (IPA renamed simple -> softisp) has lens shading correction
# upstream (`Lsc`, polynomial or table, applied by the GPU ISP), which replaced the local radial-LSC patch that 0.7.2
# needed. Apps reach the camera through PipeWire/WirePlumber's libcamera monitor.
#
# Tuning file: files/ov05c10.yaml, from Ubuntu's /etc/libcamera/ipa/simple/ov05c10.yaml (black level 64@10 bit, CCMs
# from the Windows tuning at 70%, Lsc from a flat-field calibration at strength 0.8, converted to the upstream
# polynomial form). libcamera looks it up under the IPA module's name, so it lives in ipa/softisp/.
{ pkgs, ... }:

{
  services.pipewire.enable = true;

  environment.systemPackages = [ pkgs.libcamera ]; # cam, libcamerify

  environment.etc."libcamera/ipa/softisp/ov05c10.yaml".source = ./files/ov05c10.yaml;

  # nixpkgs' libcamera looks for tuning files in its own store path only. sessionVariables also reach the systemd
  # user manager (PAM), so PipeWire and WirePlumber see it too.
  environment.sessionVariables.LIBCAMERA_IPA_CONFIG_PATH = "/etc/libcamera/ipa";
}
