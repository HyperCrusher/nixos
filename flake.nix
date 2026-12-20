{
  description = "NixOS configuration with Hyprland and Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    gtk-themes = {
      url = "github:HyperCrusher/gtk-themes";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wpsFonts.url = "github:hypercrusher/wpsfonts";

    hyprsplit.url = "github:shezdy/hyprsplit";

    wallpapers = {
      url = "github:HyperCrusher/wallpapers";
      flake = false;
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    emacs-overlay.url = "github:nix-community/emacs-overlay";

    llm-agents.url = "github:numtide/llm-agents.nix";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-secrets = {
      url = "git+ssh://git@github.com/HyperCrusher/nix-secrets.git";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";

      machines = builtins.attrNames (
        nixpkgs.lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts)
      );
    in
    {
      nixosConfigurations = nixpkgs.lib.genAttrs machines (
        machine:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs machine; };
          modules = [
            ./hosts/${machine}
          ];
        }
      );

      homeConfigurations.Hyper = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        extraSpecialArgs = { inherit inputs; };
        modules = [
          ./home/arch.nix
        ];
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      devShells.${system}.default = nixpkgs.legacyPackages.${system}.mkShellNoCC {
        packages = with nixpkgs.legacyPackages.${system}; [
          nixfmt-tree
          nil
        ];
      };
    };
}
