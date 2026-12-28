{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "work-laptop";
  # Choose a bootloader and any GPU-specific settings when preparing this host.
  system.stateVersion = "26.05";
}
