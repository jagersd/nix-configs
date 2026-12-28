{ pkgs, ... }:
{
  # Log in once with: sudo netbird up
  services.netbird = {
    enable = true;
    ui.enable = true;
    # Reach company networks that are routed through NetBird.
    useRoutingFeatures = "client";
  };

  # OpenVPN for the AWS and Azure VPNs; neither vendor client is in nixpkgs.
  # Import profiles with nmcli, see docs/setup.md. Never commit them: they can
  # contain private keys.
  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
}
