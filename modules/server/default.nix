{ ... }:
{
  services.openssh = {
    enable = true;
    authorizedKeysInHomedir = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.caddy = {
    enable = true;
    openFirewall = true;
  };

  users.users.stefan.linger = true;
}
