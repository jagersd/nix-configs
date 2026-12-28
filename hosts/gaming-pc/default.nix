{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "gaming-pc";
  # Choose a bootloader and GPU-specific settings when preparing this host.
  system.stateVersion = "26.05";
}
