{
  description = "gazab's NixOS machines";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";

    # A second, deliberately un-followed nixpkgs for packages that release far
    # faster than the stable branch backports them. Costs an extra tree to
    # fetch and evaluate; used only where a module opts in by `package`.
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";

    # orca (onorca.dev) is not in nixpkgs; this flake packages it and ~250 other
    # agent tools, rebuilt daily. Deliberately not following nixpkgs: it pins
    # nixpkgs-unstable itself, and repointing it at ours would miss its binary
    # cache and risk an attr it expects being absent.
    llm-agents.url = "github:numtide/llm-agents.nix";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    nixflix.url = "github:kiriwalawren/nixflix";
    nixflix.inputs.nixpkgs.follows = "nixpkgs";

    noctalia.url = "github:noctalia-dev/noctalia";
    noctalia.inputs.nixpkgs.follows = "nixpkgs";

    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      mkHost = { hostname, modules, system ? "x86_64-linux" }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./modules/nixos/common.nix
            { networking.hostName = hostname; }
          ] ++ modules;
        };
    in {
      nixosConfigurations = {
        helios = mkHost {
          hostname = "helios";
          modules = [
            ./hosts/helios
            inputs.nixos-hardware.nixosModules.framework-amd-ai-300-series
            inputs.agenix.nixosModules.default
            inputs.nixflix.nixosModules.default
          ];
        };
        
        icarus = mkHost {
          hostname = "icarus";
          modules = [
            ./hosts/icarus
          ];
        };

        nixos = mkHost {
          hostname = "nixos";
          modules = [
            ./hosts/wsl
            inputs.nixos-wsl.nixosModules.default
          ];
        };
      };
    };
}
