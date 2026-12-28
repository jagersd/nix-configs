{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "gaming-pc";
  # The AMD GPU needs no extra driver: amdgpu is in the kernel, Mesa in NixOS.

  # Set once on first install; do not change this during ordinary updates.
  system.stateVersion = "26.11";
}
