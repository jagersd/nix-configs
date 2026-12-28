{ config, ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Keeps the user service running after logout and starts it at boot.
  users.users.stefan = {
    linger = true;
    openssh.authorizedKeys.keys = import ../../hosts/server/authorized-keys.nix;
  };

  assertions = [{
    assertion = config.users.users.stefan.openssh.authorizedKeys.keys != [ ];
    message = "Add an SSH public key to hosts/server/authorized-keys.nix before installing the server.";
  }];
}
