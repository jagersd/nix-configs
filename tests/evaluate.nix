# Run with: nix eval --impure --json --file tests/evaluate.nix
# The fake filesystem is used only for evaluation; it is never
# imported into the actual hosts and must not be used for installation.
let
  flake = builtins.getFlake ("path:" + toString ../.);
  lib = flake.inputs.nixpkgs.lib;
  names = [ "vm" "vm-headless" "personal-laptop" "gaming-pc" "work-laptop" "server" ];

  evaluate = name: { rootless ? true }:
    let
      host = flake.nixosConfigurations.${name}.extendModules {
        modules = [
          ({ lib, ... }: {
            # Low priority: a real hardware file replaces these.
            fileSystems."/" = {
              device = lib.mkOverride 1400 "/dev/test-only";
              fsType = lib.mkOverride 1400 "ext4";
            };
            nixpkgs.hostPlatform = "x86_64-linux";
          })
        ] ++ lib.optional (!rootless) {
          fleet.containers.rootless = false;
        };
      };
      c = host.config;
      desktop = builtins.elem name [ "vm" "personal-laptop" "gaming-pc" "work-laptop" ];
      gaming = builtins.elem name [ "personal-laptop" "gaming-pc" ];
      server = name == "server";
      webPortsOpen = lib.all (port: builtins.elem port c.networking.firewall.allowedTCPPorts) [ 80 443 ];
    in
      assert c.programs.sway.enable == desktop;
      assert c.programs.noctalia.enable == desktop;
      assert c.services.displayManager.noctalia-greeter.enable == desktop;
      assert c.services.greetd.enable == desktop;
      assert c.programs.steam.enable == gaming;

      # Exactly one Docker daemon; only the root one uses the docker group.
      assert c.virtualisation.docker.rootless.enable == rootless;
      assert c.virtualisation.docker.rootless.setSocketVariable == rootless;
      assert c.virtualisation.docker.enable == !rootless;
      assert builtins.elem "docker" c.users.users.stefan.extraGroups == !rootless;
      assert c.users.users.stefan.autoSubUidGidRange;

      assert c.boot.loader.systemd-boot.enable;

      assert c.services.netbird.enable == (name == "work-laptop");

      assert (c.specialisation ? stock-kernel) == (name == "gaming-pc");

      assert c.users.users.stefan.linger == (if server then true else null);
      assert c.services.caddy.enable == server;
      assert webPortsOpen == server;
      assert !server || !c.services.openssh.settings.PasswordAuthentication;
      assert !server || builtins.elem "%h/.ssh/authorized_keys" c.services.openssh.authorizedKeysFiles;

      # Forcing the system derivation also evaluates NixOS module assertions.
      c.system.build.toplevel.drvPath;
in
lib.genAttrs names (name: evaluate name { })
// { vm-rootful-docker = evaluate "vm" { rootless = false; }; }
