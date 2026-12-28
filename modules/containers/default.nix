{ pkgs, ... }:
{
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
    # Docker's CLI package includes the Compose plugin for `docker compose`.
    package = pkgs.docker.override { composeSupport = true; };
  };

  # Rootless containers need subordinate user and group IDs.
  users.users.stefan.autoSubUidGidRange = true;
}
