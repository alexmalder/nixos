{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    apple-fonts = {
      url = "github:Lyndeno/apple-fonts.nix";
    };
    happ-nix = {
      url = "github:d4hl/happ-nix/release";
    };
  };

  outputs = { self, nixpkgs, home-manager, agenix, happ-nix, apple-fonts, ... }: {
    nixosConfigurations.devopsfaith-desktop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit apple-fonts; };
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        agenix.nixosModules.default
        happ-nix.nixosModules.default
      ];
    };
  };
}

