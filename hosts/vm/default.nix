{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "nixvm";
  services.qemuGuest.enable = true;

  zramSwap.enable = true;
  services.openssh = {
    enable = true;
    settings = {
        PasswordAuthentication = true;
        PermitRootLogin = "no";
    };
  };

  system.stateVersion = "26.11";
}
