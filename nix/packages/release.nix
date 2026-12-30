# `nix run .#release`: chooses the next version, and tags it. docs/releasing.md says how it works.
{
  writeShellApplication,
  coreutils,
  gh,
  git-cliff,
  gitMinimal,
  gnused,
}:
writeShellApplication {
  name = "release";
  runtimeInputs = [
    coreutils
    gh
    git-cliff
    gitMinimal
    gnused
  ];
  text = builtins.readFile ../release.sh;
  meta.description = "Make a release of Tyto from the commits on main";
}
