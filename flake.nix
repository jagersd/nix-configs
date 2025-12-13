{
  description = "A simple NixOS flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.nixvm = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/vm/default.nix
      ];
    };
    nixosConfigurations.home-assistent = nixpkgs.lib.nixosSystem {
      modules = [./hosts/home-assistent/default.nix]; 
    };
  };
}
