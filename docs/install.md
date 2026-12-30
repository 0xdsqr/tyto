# Install Tyto

Tyto needs a Mac with Apple silicon and macOS 15 or newer. For chats it also needs [Codex](https://github.com/openai/codex) or [Claude Code](https://code.claude.com/docs), signed in as you use it in a terminal. Terminals work without either.

Pick one way. With Nix, use the first or the second. Without it, use the third.

## 1. Nix

```sh
nix run github:0xdsqr/tyto               # try it
nix profile install github:0xdsqr/tyto   # keep it, and start it with `tyto`
nix profile upgrade tyto                 # get a newer one
```

Nix builds Tyto on your Mac, which takes a minute or two. This is the newest commit. For a release, add its tag: `github:0xdsqr/tyto/v0.1.0`.

If Nix says that flakes are experimental, add `--extra-experimental-features 'nix-command flakes'` after `nix`.

## 2. Your Nix config

Add the input to your flake:

```nix
{
  inputs.tyto.url = "github:0xdsqr/tyto";
}
```

Then use it in Home Manager, where `inputs` has to be in `extraSpecialArgs`:

```nix
{ inputs, ... }:
{
  imports = [ inputs.tyto.homeModules.default ];

  programs.tyto = {
    enable = true;
    settings = {
      appearance.theme = "dark";
      terminal.font_size = 14;
    };
  };
}
```

[Settings](settings.md) lists what `settings` takes. Leave it out to choose them in the app.

With nix-darwin alone, add `inputs.tyto.packages.aarch64-darwin.default` to `environment.systemPackages`.

## 3. Download

```sh
curl -fL https://github.com/0xdsqr/tyto/releases/latest/download/Tyto-macos-arm64.zip -o /tmp/tyto.zip
ditto -x -k /tmp/tyto.zip /Applications
open /Applications/Tyto.app
```

For a newer version, quit Tyto and run it again.

You can also [download it](https://github.com/0xdsqr/tyto/releases/latest/download/Tyto-macos-arm64.zip) in a browser and move it to Applications. Then macOS says that it can't check Tyto. Open System Settings, then Privacy & Security, and click Open Anyway. macOS only does this for what a browser downloads.

To check that GitHub built your download from this repository, run `gh attestation verify /tmp/tyto.zip --repo 0xdsqr/tyto`.

## Remove it

Delete Tyto from Applications, run `nix profile remove tyto`, or take it out of your config. Your settings stay in `~/.config/tyto`, and your chats in `~/.local/state/tyto`, until you delete those too.
