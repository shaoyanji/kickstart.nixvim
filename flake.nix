{
  description = "A minimal Neovim configuration built on nixvim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixvim.url = "github:nix-community/nixvim";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = {
    nixpkgs,
    nixvim,
    neovim-nightly-overlay,
    flake-parts,
    ...
  } @ inputs: let
    module = {
      imports = [
        (import ./nixvim.nix {})
        ({
          lib,
          pkgs,
          ...
        }: let
          system = pkgs.stdenv.hostPlatform.system;
        in {
          package = lib.mkIf (neovim-nightly-overlay.packages ? ${system}) (
            lib.mkDefault neovim-nightly-overlay.packages.${system}.default
          );
        })
      ];
    };
  in
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      perSystem = {
        pkgs,
        system,
        ...
      }: let
        nvim = nixvim.legacyPackages.${system}.makeNixvimWithModule {
          inherit pkgs;
          inherit module;
        };
      in {
        packages.default = nvim;
        apps.default = {
          type = "app";
          program = "${nvim}/bin/nvim";
        };

        # `nix flake check` builds this and starts the editor headless; CI runs
        # the same command (.github/workflows/ci.yml).
        checks.default =
          nixvim.lib.${system}.check.mkTestDerivationFromNixvimModule {inherit pkgs module;};

        formatter = pkgs.alejandra;
      };

      flake = {
        nixosModules.default = {
          imports = [inputs.nixvim.nixosModules.nixvim];
          programs.nixvim = module;
        };

        homeManagerModules.default = {
          imports = [inputs.nixvim.homeModules.nixvim];
          programs.nixvim = module;
        };

        darwinModules.default = {
          imports = [inputs.nixvim.darwinModules.nixvim];
          programs.nixvim = module;
        };
      };
    };
}
