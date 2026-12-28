{ inputs, lib, pkgs, ... }:
{
  # BORE is the scheduler built into this kernel variant; it is not an SCX daemon.
  nixpkgs.overlays = [ inputs.cachyos-kernel.overlays.pinned ];
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore;

  # Adds a boot menu entry with the standard NixOS kernel, as a fallback.
  specialisation.stock-kernel.configuration = {
    boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
  };

  # This is a third-party cache; see docs/setup.md before using it for a first build.
  nix.settings = {
    extra-substituters = [ "https://cache.lantian.pub/lantian" ];
    extra-trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
  };
}
