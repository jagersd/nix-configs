{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Language runtimes are selected with mise, not installed system-wide here.
    mise

    # Search Nix packages and options in the terminal; see docs/setup.md.
    fzf
    nix-search-tv

    # Tools that Neovim plugins use to build and install things.
    gcc
    gnumake
    tree-sitter
    unzip

    tmux
  ];

  # Lets ready-made Linux programs run, such as runtimes installed by mise.
  # These libraries are added to NixOS's default set, which already has zlib,
  # openssl, curl and others.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib # C++ runtime, needed by Node
      expat
      glib
      icu # .NET
      krb5 # .NET
      libffi
      libxcrypt-legacy # older Python and Ruby builds
      ncurses
      readline
      sqlite
    ];
  };
}
