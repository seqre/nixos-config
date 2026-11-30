# Desktop environment for hosts with a display (secorbit, secomet). Not imported by seculab.
{ ... }:

{
  networking.networkmanager.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
}
