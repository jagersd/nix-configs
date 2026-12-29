{
  description = "NixOS configurations for my machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Keep the kernel's own nixpkgs input for compatibility and cache hits.
    cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
  };

  outputs = inputs@{ nixpkgs, ... }:
    let
      mkHost = modules: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [ ./modules/common ] ++ modules;
      };
    in
    {
      nixosConfigurations = {
        vm = mkHost [
          ./hosts/vm
          ./modules/containers
          ./modules/development
          ./modules/desktop
        ];
        vm-headless = mkHost [
          ./hosts/vm
          ./modules/containers
          ./modules/development
        ];
        personal-laptop = mkHost [
          ./hosts/personal-laptop
          ./modules/containers
          ./modules/development
          ./modules/desktop
          ./modules/gaming
        ];
        gaming-pc = mkHost [
          ./hosts/gaming-pc
          ./modules/containers
          ./modules/development
          ./modules/desktop
          ./modules/gaming
          ./modules/cachyos
        ];
        work-laptop = mkHost [
          ./hosts/work-laptop
          ./modules/containers
          ./modules/development
          ./modules/desktop
          ./modules/virtualization
        ];
        server = mkHost [
          ./hosts/server
          ./modules/containers
          ./modules/server
        ];
      };
    };
}
