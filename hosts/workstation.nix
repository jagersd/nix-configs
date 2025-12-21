{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    alacritty
    usbutils
    btop
    libnotify
    jq
    yq
    killall
  ];
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];
}
