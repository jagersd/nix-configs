{ pkgs, ... }:
{
  # Language runtimes are selected with mise, not installed system-wide here.
  environment.systemPackages = [ pkgs.mise ];
}
