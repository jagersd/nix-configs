{ pkgs, lib, ... }:
{
  time.timeZone = "Europe/Amsterdam";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "nl_NL.UTF-8";
    LC_IDENTIFICATION = "nl_NL.UTF-8";
    LC_MEASUREMENT = "nl_NL.UTF-8";
    LC_MONETARY = "nl_NL.UTF-8";
    LC_NAME = "nl_NL.UTF-8";
    LC_NUMERIC = "nl_NL.UTF-8";
    LC_PAPER = "nl_NL.UTF-8";
    LC_TELEPHONE = "nl_NL.UTF-8";
    LC_TIME = "nl_NL.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "alt-intl";
  };

  console.keyMap = "us";

  nix.settings.experimental-features = lib.mkForce [ "nix-command" "flakes" ];
  users.groups.wheel = {};
  security.sudo.enable = true;
  security.sudo.wheelNeedsPassword = true;


  users.users.stefan = {
    isNormalUser = true;
    description = "Stefan";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      neovim
      tmux
      ripgrep
      git
      htop
    ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;
  services.udisks2.enable = true;
}
