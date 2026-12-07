{
  inputs = {
    nixpkgsPersonal.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgsHomelab.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgsStable.url = "github:nixos/nixpkgs/nixos-26.11";

    nixvim-config.url = "github:kubamik2/nixvim-config";
    nix-templates.url = "github:kubamik2/nix-templates";

    agenix.url = "github:ryantm/agenix";

    secrets = {
      url = "git+ssh://git@github.com/kubamik2/secrets.git";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgsPersonal,
      nixpkgsHomelab,
      nixpkgsStable,
      nixvim-config,
      nix-templates,
      secrets,
      agenix,
    }@inputs:
    let
      agenixRegistry = import "${secrets}/agenixRegistry.nix";
      vars = import "${secrets}/vars.nix";
      buildSpecialArgs = nixpkgs: {
        inherit inputs agenixRegistry vars;
        helpers = import ./helpers nixpkgs.lib;
      };
    in
    {
      nixosConfigurations = {
        desktop = nixpkgsPersonal.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = buildSpecialArgs nixpkgsPersonal;
          modules = [
            ./hosts/desktop/configuration.nix
            agenix.nixosModules.default
          ];
        };
        laptop = nixpkgsPersonal.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = buildSpecialArgs nixpkgsPersonal;
          modules = [
            ./hosts/laptop/configuration.nix
            agenix.nixosModules.default
          ];
        };
        homelab = nixpkgsHomelab.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = buildSpecialArgs nixpkgsPersonal;
          modules = [
            ./hosts/homelab/configuration.nix
            agenix.nixosModules.default
          ];
        };
      };
    };
}
