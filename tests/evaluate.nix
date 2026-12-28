# Run with: nix eval --impure --json --file tests/evaluate.nix
# Fake filesystems and an SSH key are used only for evaluation; they are never
# imported into the actual hosts and must not be used for installation.
let
  flake = builtins.getFlake ("path:" + toString ../.);
  lib = flake.inputs.nixpkgs.lib;
  names = [ "vm" "vm-headless" "personal-laptop" "gaming-pc" "work-laptop" "server" ];
  evaluate = name:
    let
      host = flake.nixosConfigurations.${name}.extendModules {
        modules = [
          ({ ... }: {
            fileSystems."/" = { device = "/dev/test-only"; fsType = "ext4"; };
            nixpkgs.hostPlatform = "x86_64-linux";
          })
        ] ++ lib.optional (!lib.hasPrefix "vm" name) {
          boot.loader.grub.enable = true;
          boot.loader.grub.device = "nodev";
        } ++ lib.optional (name == "server") {
          users.users.stefan.openssh.authorizedKeys.keys = [ "ssh-ed25519 test-only" ];
        };
      };
      c = host.config;
      desktop = builtins.elem name [ "vm" "personal-laptop" "gaming-pc" "work-laptop" ];
      gaming = builtins.elem name [ "personal-laptop" "gaming-pc" ];
    in
      assert c.programs.sway.enable == desktop;
      assert c.programs.steam.enable == gaming;
      assert c.virtualisation.docker.rootless.enable;
      assert c.virtualisation.docker.rootless.setSocketVariable;
      assert !c.virtualisation.docker.enable;
      assert c.users.users.stefan.autoSubUidGidRange;
      assert !(builtins.elem "docker" c.users.users.stefan.extraGroups);
      assert builtins.elem "default.target" c.systemd.user.services.docker.wantedBy;
      assert c.users.users.stefan.linger == (if name == "server" then true else null);
      assert (name != "server" || !c.services.openssh.settings.PasswordAuthentication);
      # Forcing the system derivation also evaluates NixOS module assertions.
      c.system.build.toplevel.drvPath;
in
lib.genAttrs names evaluate
