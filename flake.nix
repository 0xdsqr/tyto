{
  description = "Tyto, a native window for terminals and coding agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
    }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          let
            pkgs = nixpkgs.legacyPackages.${system};
          in
          f {
            inherit pkgs;
            packages = self.packages.${system};
            treefmt = (treefmt-nix.lib.evalModule pkgs ./nix/treefmt.nix).config.build;
          }
        );
    in
    {
      packages = forAllSystems ({ pkgs, ... }: import ./nix/packages { inherit pkgs; });

      devShells = forAllSystems (
        {
          pkgs,
          packages,
          treefmt,
        }:
        {
          default = pkgs.callPackage ./nix/devshell.nix {
            inherit (packages) blood;
            treefmt = treefmt.wrapper;
          };
        }
      );

      homeModules.default = import ./nix/home-manager.nix { inherit self; };

      # Building a package also lints and tests it, so this is everything there is to check.
      checks = forAllSystems (
        { packages, treefmt, ... }: packages // { formatting = treefmt.check self; }
      );

      formatter = forAllSystems ({ treefmt, ... }: treefmt.wrapper);
    };
}
