{
  description = "NixOS 26.11 para Oracle Cloud Ampere A1 (neit-fabric)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, disko, ... }: {
    nixosConfigurations.neit-fabric = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      modules = [
        disko.nixosModules.disko
        ./modules/modules.nix
        ./hardware-configuration.nix
        ./configuration.nix
      ];
    };
  };
}
