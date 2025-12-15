{ pkgs, config, ... }:
{
  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };
  users.users.stefan.extraGroups = [ "docker" ];
}
