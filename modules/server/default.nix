{ ... }:
{
  services.openssh = {
    enable = true;
    # Keys are not kept in this public repository. Add yours on the server
    # itself, see docs/setup.md; without one, only the console works.
    authorizedKeysInHomedir = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Caddy owns ports 80 and 443, so rootless containers do not need them. It
  # requests HTTPS certificates itself; add sites in hosts/server/default.nix.
  services.caddy = {
    enable = true;
    openFirewall = true;
  };

  # Keeps the user service running after logout and starts it at boot.
  users.users.stefan.linger = true;
}
