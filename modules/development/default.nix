{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    mise
    fzf
    nix-search-tv
    gcc
    gnumake
    tree-sitter
    unzip
    tmux
    starship
    nixd
  ];

  # Lets ready-made Linux programs run, such as runtimes installed by mise.
  # These libraries are added to NixOS's default set, which already has zlib,
  # openssl, curl and others.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      expat
      glib
      libffi
      ncurses
      readline
      sqlite
    ];
  };
}
