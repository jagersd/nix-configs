{ pkgs, ... }:
{
  # Unfree packages, which Steam needs, are allowed in modules/desktop.
  programs.steam = {
    enable = true;

    # Community Proton build; choose it per game in Steam.
    extraCompatPackages = [ pkgs.proton-ge-bin ];

    # Copy installed games between machines at home instead of downloading them.
    localNetworkGameTransfers.openFirewall = true;
  };

  environment.systemPackages = [ pkgs.lutris ];
}
