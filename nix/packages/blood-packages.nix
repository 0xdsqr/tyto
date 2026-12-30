# The packages in package.lock, fetched ahead because builds have no network. The hash changes with
# package.lock: set it to lib.fakeHash, build, and copy the hash that Nix prints.
{
  lib,
  stdenvNoCC,
  blood,
  cacert,
  gitMinimal,
}:
stdenvNoCC.mkDerivation {
  name = "tyto-packages";
  src = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.unions [
      ../../workspace.blood
      ../../package.lock
      (lib.fileset.fileFilter (file: file.name == "package.blood") ../..)
    ];
  };
  nativeBuildInputs = [
    blood
    cacert
    gitMinimal
  ];
  # The git folder is only for fetching again, and is different each time.
  buildPhase = ''
    HOME="$TMPDIR" BLOOD_PKG_CACHE="$out" blood pkg fetch
    rm -rf "$out/git"
  '';
  dontInstall = true;
  dontFixup = true;
  outputHashMode = "recursive";
  outputHash = "sha256-5csYWwqyw27YHdY6wIfUHQfrX5KXB/7tNVHB7wdAark=";
}
