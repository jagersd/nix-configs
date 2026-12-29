{ config, lib, ... }:
let
  cfg = config.fleet.containers;
in
{
  options.fleet.containers.rootless = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Run Docker as the normal user. Set to false in a host's default.nix to
      use the system-wide root daemon instead.
    '';
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.rootless {
      virtualisation.docker.rootless = {
        enable = true;
        setSocketVariable = true;
      };
    })

    (lib.mkIf (!cfg.rootless) {
      virtualisation.docker.enable = true;
      users.users.stefan.extraGroups = [ "docker" ];
    })
  ];
}
