{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "server";
  # Configure any data disks when preparing this host.

  # Caddy serves ports 80 and 443 and forwards to containers on local ports.
  # Publish the container as 127.0.0.1:8080:80, then add its domain:
  # services.caddy.virtualHosts."app.example.com".extraConfig = ''
  #   reverse_proxy 127.0.0.1:8080
  # '';

  # Set once on first install; do not change this during ordinary updates.
  system.stateVersion = "26.11";
}
