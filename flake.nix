{
  description = "Custom Home Manager modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    quadlet-nix = {
      url = "github:SEIAROTg/quadlet-nix";
    };
  };

  outputs = {
    nixpkgs,
    # nixpkgs-unstable,
    nvf,
    quadlet-nix,
    ...
  }: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "aarch64-darwin"
      "x86_64-darwin"
    ];
  in {
    homeManagerModules.default = {
      imports = [
        nvf.homeManagerModules.default
        quadlet-nix.homeManagerModules.quadlet
        ./modules/default.nix
      ];
    };

    # Formatter
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
