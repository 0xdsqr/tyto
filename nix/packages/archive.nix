# The app as a download for people without Nix. Its name has no version, so that a link to the
# latest release always works.
{
  runCommand,
  zip,
  tyto,
}:
runCommand "tyto-archive-${tyto.version}" { nativeBuildInputs = [ zip ]; } ''
  cp -R ${tyto}/Applications/Tyto.app .
  chmod -R u+w Tyto.app
  # What needs the Nix store can't run on a Mac without it.
  if grep -rl "$NIX_STORE/" Tyto.app; then
    echo "These files name something in the Nix store" >&2
    exit 1
  fi
  # The same app always makes the same archive.
  find Tyto.app -exec touch --date=@315532800 {} +
  mkdir "$out"
  find Tyto.app | LC_ALL=C sort | TZ=UTC zip -qX "$out/Tyto-macos-arm64.zip" -@
''
