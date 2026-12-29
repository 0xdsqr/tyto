{
  mkShell,
  lib,
  stdenv,
  apple-sdk_15,
  blood,
  treefmt,
}:
mkShell {
  packages = [
    blood
    treefmt
  ];
  buildInputs = lib.optional stdenv.hostPlatform.isDarwin apple-sdk_15;
}
