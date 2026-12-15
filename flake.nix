{
  description = "Alex's NixOS System Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    monitorize = {
      url = "github:alexwright1324/project-monitorize";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Oracle
    box64-binfmt = {
      url = "github:Yeshey/nixos-box64-binfmt";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-modrinth = {
      url = "github:AlexWright1324/nix-modrinth";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-tmodloader = {
      url = "github:AlexWright1324/nix-tmodloader";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    website = {
      url = "git+ssh://git@github.com/alexwright1324/alexjameswright.net";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    shackbot = {
      url = "github:alexwright1324/shackbot";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Development tooling
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
    };
    pre-commit-hooks-nix = {
      url = "github:cachix/pre-commit-hooks.nix";
      inputs.nixpkgs.follows = "";
    };
  };

  outputs =
    { self, ... }@inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.pre-commit-hooks-nix.flakeModule
        ./hosts
        ./packages
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      perSystem =
        {
          config,
          system,
          pkgs,
          ...
        }:
        {
          pre-commit.settings.hooks = {
            nil.enable = true;
            nixfmt.enable = true;

            ripsecrets.enable = true; # Scan for secrets
          };

          formatter = pkgs.nixfmt;

          devShells = {
            default = pkgs.mkShell {
              inputsFrom = [
                config.pre-commit.devShell
              ];

              packages = [
                inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
                inputs.nix-modrinth.packages.${pkgs.stdenv.hostPlatform.system}.default
                (builtins.attrValues (import ./scripts { inherit pkgs; }))
              ];
            };

            immichUpload = pkgs.mkShell {
              inputsFrom = [
                config.pre-commit.devShell
              ];

              packages = with pkgs; [
                bun
                immich-cli
              ];
            };
          };
        };
    };
}
