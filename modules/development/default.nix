{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    mise
    fzf
    nix-search-tv
    gcc
    gnumake
    neovim
    tree-sitter
    unzip
    tmux
    starship
    nixd
  ];

  # Use mise's ready-made runtimes; on NixOS it compiles them by default. They
  # need nix-ld, below. Settings in ~/.config/mise/config.toml override this.
  environment.etc."mise/config.toml".text = ''
    [settings]
    all_compile = false
  '';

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
