{ inputs, lib, pkgs, ... }:
{
  imports = [ inputs.noctalia.nixosModules.default ];

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [ brightnessctl grim slurp swaylock wl-clipboard ];
  };

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  # The upstream cache is optional and can avoid building the shell locally.
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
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

  environment.systemPackages = with pkgs; [ alacritty firefox ];
}
