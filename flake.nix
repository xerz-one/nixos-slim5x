{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      self,
      ...
    }:
    with nixpkgs.lib;
    with self;
    let
      targets = systems.flakeExposed;
      forAllSystems = genAttrs targets;
      withPkgs = f: system: import nixpkgs { inherit system; } |> f;
      define = f: withPkgs f |> forAllSystems;
    in
    {
      nixosConfigurations = define (
        pkgs:
        let
          system = pkgs.stdenv.hostPlatform;
        in
        {
          slim5x = nixosSystem {
            modules = [
              { nixpkgs.buildPlatform = system; }
              ./slim5x
            ];
          };
        }
      );

      packages = define (
        pkgs:
        let
          system = pkgs.stdenv.hostPlatform.system;
          configs = nixosConfigurations.${system};
        in
        {
          slim5x-iso-installer = configs.slim5x.config.system.build.images.iso-installer;
        }
      );

      formatter = define (
        pkgs:
        inputs.treefmt-nix.lib.mkWrapper pkgs {
          programs.nixfmt.enable = true;
        }
      );
    };
}
