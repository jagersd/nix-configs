{ lib, pkgs, ... }:
{
  # Allows apps such as Steam and Slack on desktop hosts.
  nixpkgs.config.allowUnfree = true;

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [ brightnessctl grim slurp swaylock wl-clipboard ];
  };

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  # Graphical login screen; it lists Sway as the session to start.
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings.keyboard.layout = "us";
  };

  # Used only when there is no ~/.config/sway/config. Personal dotfiles win.
  environment.etc."sway/config".source = lib.mkForce ./sway-config;

  security.polkit.enable = true;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];

  environment.systemPackages = with pkgs; [ alacritty firefox ];
}
