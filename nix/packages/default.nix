{ pkgs }:
let
  inherit (pkgs) lib stdenv;
  blood = pkgs.callPackage ./blood.nix { };
in
{
  inherit blood;
  release = pkgs.callPackage ./release.nix { };
}
# Tyto runs only on Apple silicon Macs so far.
// lib.optionalAttrs (stdenv.hostPlatform.system == "aarch64-darwin") rec {
  tyto = pkgs.callPackage ./tyto.nix { inherit blood; };
  dev = tyto.override { dev = true; };
  archive = pkgs.callPackage ./archive.nix { inherit tyto; };
  default = tyto;
}
