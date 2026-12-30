# Tyto as a Mac app, which is also the `tyto` command. With `dev` it is Tyto Dev, which keeps its files
# apart, so that both can run side by side.
{
  lib,
  stdenv,
  callPackage,
  blood,
  apple-sdk_15,
  libicns,
  librsvg,
  makeWrapper,
  rcodesign,
  versionCheckHook,
  dev ? false,
}:
let
  version = import ../version.nix;
  # As in app/edition.blood.
  name = if dev then "Tyto Dev" else "Tyto";
  command = if dev then "tyto-dev" else "tyto";
  packages = callPackage ./blood-packages.nix { inherit blood; };

  code = lib.fileset.unions [
    ../../app
    ../../libs
    ../../package.lock
    ../../workspace.blood
  ];
  tests = lib.fileset.fileFilter (file: lib.hasSuffix "_tests.blood" file.name) ../..;
  sourceOf =
    fileset:
    lib.fileset.toSource {
      root = ../..;
      inherit fileset;
    };

  # Blood only uses packages that belong to whoever is building.
  configurePhase = ''
    runHook preConfigure
    cp -R --no-preserve=mode ${packages} "$TMPDIR/packages"
    export HOME="$TMPDIR" BLOOD_PKG_CACHE="$TMPDIR/packages"
    runHook postConfigure
  '';

  # A check of all the code. Each is a build of its own, so that they run side by side, are cached
  # apart, and nobody has to wait for them to install Tyto.
  check =
    name:
    stdenv.mkDerivation {
      name = "tyto-${name}";
      src = sourceOf (lib.fileset.union code ../../blood-lint.json);
      nativeBuildInputs = [ blood ];
      buildInputs = [ apple-sdk_15 ];
      inherit configurePhase;
      buildPhase = ''
        blood --frozen ${name}
        touch "$out"
      '';
      dontInstall = true;
      dontFixup = true;
    };

  infoPlist = builtins.toFile "Info.plist" (
    lib.generators.toPlist { escape = true; } {
      CFBundleName = name;
      CFBundleExecutable = command;
      CFBundleIconFile = "Tyto";
      CFBundleIdentifier = "dev.dsqr.tyto" + lib.optionalString dev ".dev";
      CFBundlePackageType = "APPL";
      CFBundleShortVersionString = version;
      CFBundleVersion = version;
      LSMinimumSystemVersion = "15.0";
      NSHighResolutionCapable = true;
    }
  );
in
stdenv.mkDerivation {
  pname = command;
  inherit version;

  # Without the tests, so that a change to one doesn't build the app again.
  src = sourceOf (
    lib.fileset.unions [
      (lib.fileset.difference code tests)
      ../../docs/assets/icon.svg
      ../../docs/credits.md
      ../../LICENSE
    ]
  );

  nativeBuildInputs = [
    blood
    libicns
    librsvg
    makeWrapper
    rcodesign
  ];
  buildInputs = [ apple-sdk_15 ];

  postPatch =
    if dev then
      # The same owl on a lighter ground, to tell the two apart in the Dock.
      ''
        substituteInPlace docs/assets/icon.svg \
          --replace-fail 'stop-color="#1c1333"' 'stop-color="#f6c98a"' \
          --replace-fail 'stop-color="#3a2866"' 'stop-color="#d98a4b"'
      ''
    else
      ''
        substituteInPlace app/edition.blood --replace-fail 'Edition = .Dev' 'Edition = .Main'
      '';

  inherit configurePhase;

  buildPhase = ''
    runHook preBuild
    blood --frozen build tyto.main -o tyto
    for size in 16 32 128 256 512 1024; do
      rsvg-convert --width "$size" docs/assets/icon.svg --output "icon-$size.png"
    done
    png2icns Tyto.icns icon-*.png
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    contents="$out/Applications/${name}.app/Contents"
    install -Dm755 tyto "$contents/MacOS/${command}"
    install -Dm644 ${infoPlist} "$contents/Info.plist"
    install -Dm644 Tyto.icns "$contents/Resources/Tyto.icns"
    install -Dm644 -t "$contents/Resources/Licenses/blood" ${blood}/share/licenses/blood/*
    install -Dm644 LICENSE "$contents/Resources/Licenses/LICENSE"
    install -Dm644 docs/credits.md "$contents/Resources/Licenses/credits.md"
    # Not a link: macOS only sees the app around the program when it is run from inside it.
    makeWrapper "$contents/MacOS/${command}" "$out/bin/${command}"
    runHook postInstall
  '';

  # Signed last, as nothing may change after that.
  dontStrip = true;
  postFixup = ''
    rcodesign sign "$out/Applications/${name}.app"
  '';

  # Starts the finished app, which only says its version.
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    inherit packages;
    tests = lib.genAttrs [ "lint" "test" ] check;
  };

  meta = {
    description = "Native window for terminals and coding agents";
    homepage = "https://github.com/0xdsqr/tyto";
    changelog = "https://github.com/0xdsqr/tyto/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = command;
    platforms = [ "aarch64-darwin" ];
  };
}
