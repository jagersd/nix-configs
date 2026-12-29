{ ... }:
{
  imports = [ ./hardware-configuration.nix ./vpn.nix ];
  networking.hostName = "work-laptop";

  # Compressed swap in memory; works with or without a swap partition.
  zramSwap.enable = true;

  # Set once on first install; do not change this during ordinary updates.
  system.stateVersion = "26.11";
}
