{ config, pkgs, lib, ...}:
{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };
  #security.polkit.enable = true;
  environment.systemPackages = with pkgs; [
    waybar
    wofi
    nemo
    brightnessctl
    playerctl
    networkmanagerapplet
    pavucontrol
    wl-clip-persist
    wl-clipboard
    hyprpaper
    hyprpolkitagent
    hypridle
    hyprlock
    hyprpicker
    hyprpaper
    swaynotificationcenter
    grim
    slurp
  ];
}
