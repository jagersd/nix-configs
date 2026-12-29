{ ... }:
{
  imports = [ ./hardware-configuration.nix ];
  networking.hostName = "nixvm";
  services.qemuGuest.enable = true;

  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS=1;
  };

#  environment.systemPackages = with pkgs; [
#    discord
#    signal-desktop
#  ];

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
