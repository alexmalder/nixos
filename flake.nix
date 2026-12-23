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
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #happ-nix = {
    #  url = "github:d4hl/happ-nix/release";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};
    happ-cli = {
      url = "github:Tr0sT/happ-cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    floorp = {
      url = "github:Floorp-Projects/Floorp-Nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { 
    self, 
    nixpkgs, 
    home-manager, 
    agenix, 
    #happ-nix, 
    happ-cli, 
    floorp, 
    apple-fonts, 
    ... 
  }: {
    nixosConfigurations.devopsfaith-desktop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit apple-fonts; };
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        agenix.nixosModules.default
        #happ-nix.nixosModules.default
        happ-cli.nixosModules.default
        # floorp
        ({ pkgs, ... }: {
          environment.systemPackages = [
            floorp.packages.${pkgs.system}.default
          ];
        })
      ];
    };
  };
}

