{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Language runtimes are selected with mise, not installed system-wide here.
    mise

    # Search Nix packages and options in the terminal; see docs/setup.md.
    fzf
    nix-search-tv
  ];
}
