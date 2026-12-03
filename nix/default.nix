{
  flake-parts,
  ...
}@inputs:
flake-parts.lib.mkFlake { inherit inputs; } {
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];
  imports = [
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    { pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      craneLib = inputs.crane.mkLib pkgs;
      tometPkgs = inputs.tomet.packages.${system};
      twritPkgs = inputs.twrit.packages.${system};
      catastoPkgs = inputs.catasto.packages.${system};
      sishoPkgs = inputs.sisho.packages.${system};
    in
    {
      packages = rec {
        tomet-wasm = pkgs.callPackage ./pkgs/tomet-wasm.nix {
          inherit craneLib;
          fenix = inputs.fenix.packages.${system};
        };
        tomet-astro = pkgs.callPackage ./pkgs/tomet-astro.nix { inherit tomet-wasm; };

        # What CI builds and sends to Cachix (.github/workflows/nix-ci.yml).
        ci = pkgs.linkFarm "ci" [
          {
            name = "tomet-wasm";
            path = tomet-wasm;
          }
          {
            name = "tomet-astro";
            path = tomet-astro;
          }
        ];
      };

      devShells.default = pkgs.callPackage ./dev.nix {
        inherit inputs;
        fenix = inputs.fenix.packages.${system};
        inherit (tometPkgs) tomet;
        inherit (inputs.tomet-convert.packages.${system}) tomet-convert;
        inherit (twritPkgs) twrit;
        inherit (catastoPkgs) catasto;
        inherit (sishoPkgs) sisho;
      };

      treefmt = import ./formatter.nix {
        inherit (tometPkgs) tomet;
      };
    };
}
