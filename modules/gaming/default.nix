{ ... }:
{
  # Steam and some games require unfree packages. Only gaming hosts allow them.
  nixpkgs.config.allowUnfree = true;
  programs.steam.enable = true;
}
