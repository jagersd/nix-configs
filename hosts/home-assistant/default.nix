{ config, pkgs, ... }:

{
  imports =
    [ 
      ../all.nix
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  networking.hostName = "home-assistant"; 
  networking.networkmanager.enable = true;
  nixpkgs.config.allowUnfree = true;
	
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    btop
  ];

  fileSystems."/mnt/external-ssd" = {
    device = "/dev/disk/by-uuid/24168c5b-d76c-46ef-a520-a1d7fb593956";
    fsType = "ext4";
    options = [ 
      "uid=1000"
      "gid=100"
      "umask=002"
      "nofail"
    ];
  };

  system.stateVersion = "25.11";
}
