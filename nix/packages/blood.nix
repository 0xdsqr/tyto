# The Blood compiler and tools, from the official release archives.
{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  llvmPackages,
  runCommand,
  runtimeShell,
  apple-sdk_15,
}:
let
  # The same as `toolchain` in workspace.blood.
  version = "0.0.26";
  hosts = {
    aarch64-darwin = {
      name = "macos-arm64";
      hash = "sha256-0FepiXMal11o2jIqXO5Ua3Lf9aBVOumn3wvzzb4r8Cg=";
    };
    aarch64-linux = {
      name = "linux-arm64";
      hash = "sha256-Xft1E8lRuAaqMsr2wr/t79B+UJVxY0Yk9fJwYq0hmHA=";
    };
    x86_64-linux = {
      name = "linux-x86_64";
      hash = "sha256-SNhVlUCDERKuNdVpnbmQ7sUXZWbu6OOsKVBf005iweY=";
    };
  };
  host =
    hosts.${stdenvNoCC.hostPlatform.system}
      or (throw "blood has no release for ${stdenvNoCC.hostPlatform.system}");

  # Blood lets the C code of packages include only their own headers and those of the system and the
  # compiler. It looks for the compiler's in `lib/clang` and `include` beside `bin`, but Nix keeps them
  # apart, and has the CUPS headers of the macOS SDK somewhere else too.
  inherit (llvmPackages) clang;
  cc = runCommand "blood-cc" { } ''
    mkdir -p $out/bin $out/lib
    printf '#!%s\nexec %s "$@"\n' ${runtimeShell} ${lib.getExe clang} > $out/bin/clang
    chmod +x $out/bin/clang
    ln -s ${lib.getLib clang.cc}/lib/clang $out/lib/clang
    ${lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
      ln -s "$(dirname "$(realpath ${apple-sdk_15.sdkroot}/usr/include/cups/cups.h)")" $out/include
    ''}
  '';
in
stdenvNoCC.mkDerivation {
  pname = "blood";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${host.name}.tar.gz";
    inherit (host) hash;
  };
  sourceRoot = ".";

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optional stdenvNoCC.hostPlatform.isLinux autoPatchelfHook;

  dontConfigure = true;
  dontBuild = true;
  # The programs are signed, and stripping them breaks that.
  dontStrip = true;

  # `blood` looks for its standard library and guides beside its real path, so they stay together.
  # The wrapper stops it from downloading another version of itself, and gives it a C compiler.
  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec/blood
    cp -R blood blood-dev std-store share $out/libexec/blood/
    install -Dm644 -t $out/share/licenses/blood LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt
    makeWrapper $out/libexec/blood/blood $out/bin/blood \
      --set-default BLOOD_TOOLCHAIN local \
      --set-default BLOOD_CC ${cc}/bin/clang
    runHook postInstall
  '';

  meta = {
    description = "Compiler and tools for the Blood programming language";
    homepage = "https://blood-lang.org";
    license = lib.licenses.mit;
    mainProgram = "blood";
    platforms = lib.attrNames hosts;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
