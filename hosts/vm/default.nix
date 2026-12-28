{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "nixvm";
  services.qemuGuest.enable = true;

  # The VM installation guide uses UEFI firmware and a mounted EFI partition.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Set once on first install; do not change this during ordinary updates.
  system.stateVersion = "26.05";
}
