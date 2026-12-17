{
  description = "NixOS and nix-darwin hosts";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Separate, stable pin used only by server hosts (see mkServer below).
    # Bump to a new release branch deliberately; `nix flake update` only moves the rev within it.
    nixpkgs-server.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      # Deliberately not following our nixpkgs: this is the revision in lanzaboote v1.2.0's own
      # flake.lock, so its stub and tool match the builds in the nix-community cache instead of
      # being compiled from source. Bump it together with the lanzaboote tag above.
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/20b1ddd1aa5ace70c9468305030aa4f9ef79671b";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Prebuilt nix-index database, used for command-not-found suggestions on macOS.
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-programs-sqlite = {
      url = "github:wamserma/flake-programs-sqlite";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixos-hardware, lanzaboote, nix-darwin, ... }@inputs:
  let
    # Headless server on the stable nixpkgs-server pin. Hostname = attribute name;
    # host-specific config lives in ./<name>/configuration.nix.
    mkServer = name: extraModules: inputs.nixpkgs-server.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./common/server
        { networking.hostName = name; }
        (./. + "/${name}/configuration.nix")
      ] ++ extraModules;
    };
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./nixos/configuration.nix
        ./configuration.nix
        lanzaboote.nixosModules.lanzaboote

        ({pkgs, lib, ...}: {
          boot.lanzaboote = {
            enable = true;
            pkiBundle = "/var/lib/sbctl";
          };
        })
      ];
    };

    nixosConfigurations.framework = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./framework/configuration.nix
        ./configuration.nix
        ./framework/hardware-configuration.nix
        ./framework/suspend-and-hibernate.nix
        nixos-hardware.nixosModules.framework-13-7040-amd
      ];
    };

    nixosConfigurations.minipc = mkServer "minipc" [ ];

    darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
      specialArgs = { inherit inputs; };
      modules = [ ./darwin/configuration.nix ];
    };
  };
}
