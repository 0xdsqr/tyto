{
  projectRootFile = "flake.nix";

  programs = {
    nixfmt.enable = true;
    deadnix.enable = true;
    statix.enable = true;
    shfmt.enable = true;
    # The workflows of GitHub: mistakes, and what makes them unsafe.
    actionlint.enable = true;
    zizmor.enable = true;
  };
}
