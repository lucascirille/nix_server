{
  description = "NixOS 26.11 para Oracle Cloud Ampere A1 (neit-fabric)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Repo privado por SSH: requiere agente o clave SSH autorizada al evaluar/actualizar el flake
    shulkersync-manifest-gen = {
      url = "git+ssh://git@github.com/lucascirille/shulkersync-manifest-gen.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, disko, sops-nix, shulkersync-manifest-gen, ... }: {
    nixosConfigurations.neit-fabric = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      # Inyecta el input del generador para que modules/shulkersync.nix construya su paquete
      specialArgs = {
        inherit shulkersync-manifest-gen;
      };
      modules = [
        disko.nixosModules.disko
        sops-nix.nixosModules.sops
        ./modules/modules.nix
        ./hardware-configuration.nix
        ./configuration.nix
      ];
    };
  };
}
