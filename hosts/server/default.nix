{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "server";
  # Choose a bootloader and configure any data disks when preparing this host.
  system.stateVersion = "26.05";
}
