{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    alacritty
    usbutils
  ];
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];
}
