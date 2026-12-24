{
  description = "Custom Home Manager modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    quadlet-nix = {
      url = "github:SEIAROTg/quadlet-nix";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nvf,
    quadlet-nix,
    ...
  }: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "aarch64-darwin"
    ];
  in {
    homeManagerModules.default = {
      imports = [
        nvf.homeModules.default
        quadlet-nix.homeManagerModules.quadlet
        ./modules/default.nix
      ];
    };

    homeConfigurations.ci = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages."x86_64-linux";
      modules = [
        self.homeManagerModules.default
        ./modules/hmTemplate
        ./tests/ci.nix
        {hmModules.hmTemplate.enable = true;}
      ];
    };

    checks.x86_64-linux = {
      ci-eval = self.homeConfigurations.ci.activationPackage;
    };

    # Formatter
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
