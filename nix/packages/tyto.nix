# Tyto as a Mac app, which is also the `tyto` command.
{
  lib,
  stdenv,
  stdenvNoCC,
  blood,
  apple-sdk_15,
  cacert,
  gitMinimal,
  libicns,
  librsvg,
  makeWrapper,
  rcodesign,
}:
let
  version = "0.1.0";

  # The packages in package.lock, fetched ahead because builds have no network. The hash changes
  # with package.lock: set it to lib.fakeHash, build, and copy the hash that Nix prints.
  packages = stdenvNoCC.mkDerivation {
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
    outputHash = "sha256-HDYEUS10NYsHWYuxFc0uM8XL1twu5Sg1syQEBw1P9dM=";
  };

  infoPlist = builtins.toFile "Info.plist" (
    lib.generators.toPlist { escape = true; } {
      CFBundleName = "Tyto";
      CFBundleExecutable = "tyto";
      CFBundleIconFile = "Tyto";
      CFBundleIdentifier = "dev.dsqr.tyto";
      CFBundlePackageType = "APPL";
      CFBundleShortVersionString = version;
      CFBundleVersion = version;
      LSMinimumSystemVersion = "15.0";
      NSHighResolutionCapable = true;
    }
  );
in
stdenv.mkDerivation {
  pname = "tyto";
  inherit version;

  src = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.unions [
      ../../app
      ../../blood-lint.json
      ../../docs/assets/icon.svg
      ../../docs/credits.md
      ../../libs
      ../../package.lock
      ../../workspace.blood
    ];
  };

  nativeBuildInputs = [
    blood
    libicns
    librsvg
    makeWrapper
    rcodesign
  ];
  buildInputs = [ apple-sdk_15 ];

  # Blood only uses packages that belong to whoever is building.
  configurePhase = ''
    runHook preConfigure
    cp -R --no-preserve=mode ${packages} "$TMPDIR/packages"
    export HOME="$TMPDIR" BLOOD_PKG_CACHE="$TMPDIR/packages"
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    blood --frozen build tyto.main -o tyto
    for size in 16 32 128 256 512 1024; do
      rsvg-convert --width "$size" docs/assets/icon.svg --output "icon-$size.png"
    done
    png2icns Tyto.icns icon-*.png
    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    blood --frozen lint
    blood --frozen test
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    contents="$out/Applications/Tyto.app/Contents"
    install -Dm755 tyto "$contents/MacOS/tyto"
    install -Dm644 ${infoPlist} "$contents/Info.plist"
    install -Dm644 Tyto.icns "$contents/Resources/Tyto.icns"
    install -Dm644 -t "$contents/Resources/Licenses/blood" ${blood}/share/licenses/blood/*
    install -Dm644 docs/credits.md "$contents/Resources/Licenses/credits.md"
    # Not a link: macOS only sees the app around the program when it is run from inside it.
    makeWrapper "$contents/MacOS/tyto" "$out/bin/tyto"
    runHook postInstall
  '';

  # Signed last, as nothing may change after that.
  dontStrip = true;
  postFixup = ''
    rcodesign sign "$out/Applications/Tyto.app"
  '';

  meta = {
    description = "Native window for terminals and coding agents";
    homepage = "https://github.com/0xdsqr/tyto";
    mainProgram = "tyto";
    platforms = [ "aarch64-darwin" ];
  };
}
