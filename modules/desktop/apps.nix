{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    alacritty
    firefox
    brave

    # Files
    nemo-with-extensions
    file-roller # archives, also from Nemo
    gnome-disk-utility
    baobab

    # Viewers and media
    papers # PDF
    loupe # images
    mpv # video and audio

    # Tools
    pwvucontrol # audio devices and volume per app
    gnome-calculator

    everforest-gtk-theme
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
    # Emoji and characters missing from the fonts above.
    noto-fonts
    noto-fonts-color-emoji
  ];

  # Trash, network folders and phones in Nemo, and mounting USB drives.
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # Lets apps store passwords safely; unlocked at login.
  services.gnome.gnome-keyring.enable = true;

  # Default theme; personal settings win. GTK 3 apps such as Nemo follow it,
  # newer GNOME apps only turn dark.
  programs.dconf.profiles.user.databases = [{
    settings."org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Everforest-Dark";
      icon-theme = "Everforest-Dark";
    };
  }];
}
