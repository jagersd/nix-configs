{pkgs,... }:

{
  imports = [
      ./hardware-configuration.nix
    ../all.nix
    ../../common/desktops/sway.nix
  ];

  # Bootloader.
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/vda";
  boot.loader.grub.useOSProber = true;

  networking.hostName = "nixvm"; 

  # Enable networking
  networking.networkmanager.enable = true;
  nix = {
    package = pkgs.nix;
    settings.experimental-features = [ "nix-command" "flakes"];
  };

  services.xserver.enable = true;

  services.xserver.displayManager.gdm.enable = true;

  services.printing.enable = false;
  services.openssh.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    wget
    libcap
    go 
    gcc
    curl
    fastfetch
    rustc
    cargo
    nodejs_22
  ];

  system.stateVersion = "25.11";
}

