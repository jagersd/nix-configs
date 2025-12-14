{
  description = "A simple NixOS flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.nixvm = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/vm/default.nix
      ];
    };
    nixosConfigurations."home-assistant" = nixpkgs.lib.nixosSystem {
      modules = [
	./hosts/home-assistant/default.nix
      ]; 
    };
    nixosConfigurations.traveler = nixpkgs.lib.nixosSystem {
      modules = [
	./hosts/traveler/default.nix
      ]; 
    };
  };
}
