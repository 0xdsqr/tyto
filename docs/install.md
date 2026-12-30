# Install Tyto

Tyto is pre-alpha, so expect it to break and change. It needs:

- A Mac with Apple silicon, and macOS 15 or newer.
- For chats, [Codex](https://github.com/openai/codex) or [Claude Code](https://code.claude.com/docs), signed in as you use it in a terminal. Tyto runs that one, and never asks for your login. Terminals work without either.

| Way | Good for |
|---|---|
| [Nix](#with-nix) | Trying it, or following the newest commit |
| [Home Manager or nix-darwin](#in-your-nix-config) | Having the app and its settings in your config |
| [curl](#with-curl) | A Mac without Nix |
| [Download](#from-the-browser) | The same, without a terminal |
| [Source](#from-source) | Changing Tyto |

**There is no release yet.** Until the first one, only the ways with Nix and from source work.

## With Nix

Try it without installing it:

```sh
nix run github:0xdsqr/tyto
```

Install it, and get newer ones later:

```sh
nix profile install github:0xdsqr/tyto
nix profile upgrade tyto
```

Then start it with `tyto`. Nix builds it on your Mac, which takes a minute or two the first time.

That is the newest commit. For one release, add its tag, such as `github:0xdsqr/tyto/v0.1.0`. If Nix says that `nix-command` or `flakes` is an experimental feature, add `--extra-experimental-features 'nix-command flakes'` after `nix`.

## In your Nix config

Add Tyto to the inputs of your flake:

```nix
{
  inputs.tyto.url = "github:0xdsqr/tyto";
}
```

With **Home Manager**, import the module. It installs the app, and can write its settings:

```nix
{ inputs, ... }:
{
  imports = [ inputs.tyto.homeModules.default ];

  programs.tyto = {
    enable = true;
    settings = {
      appearance.theme = "dark";
      terminal.font_size = 14;
      keyboard.new_terminal = "cmd+t";
    };
  };
}
```

`inputs` has to reach your modules, usually with `extraSpecialArgs = { inherit inputs; };`. With `settings`, Nix owns the settings, and changes in the app last until you quit. Leave `settings` out to choose them in the app. [Settings](settings.md) lists all of them.

With only **nix-darwin**, install the app and choose the settings in it:

```nix
{ inputs, ... }:
{
  environment.systemPackages = [ inputs.tyto.packages.aarch64-darwin.default ];
}
```

## With curl

```sh
curl -fLO https://github.com/0xdsqr/tyto/releases/latest/download/Tyto-macos-arm64.zip
ditto -x -k Tyto-macos-arm64.zip /Applications
open /Applications/Tyto.app
```

For a newer version, quit Tyto and run it again.

## From the browser

1. Download [Tyto-macos-arm64.zip](https://github.com/0xdsqr/tyto/releases/latest/download/Tyto-macos-arm64.zip) and open it.
2. Move Tyto to your Applications folder, and open it there.
3. macOS says that it can't check Tyto. Open System Settings, then Privacy & Security, and click Open Anyway. It only asks once for each version.

Browsers mark what they download, and macOS checks marked apps with Apple, where Tyto isn't registered. `curl` and Nix don't mark anything, so it doesn't ask there.

## From source

```sh
git clone https://github.com/0xdsqr/tyto
cd tyto
nix build
open result/Applications/Tyto.app
```

`nix develop` has everything to work on it, Blood included, and `nix flake check` runs all checks.

## Check a download

GitHub signs a proof that it built the download from this repository:

```sh
gh attestation verify Tyto-macos-arm64.zip --repo 0xdsqr/tyto
```

`SHA256SUMS` in each release has the checksums.

## Your files

Updating or removing the app leaves these alone. Delete them to start over.

| What | Where |
|---|---|
| Settings | `~/.config/tyto` |
| Chats, and how you left the window | `~/.local/state/tyto` |

To remove the app, delete it from Applications, run `nix profile remove tyto`, or take it out of your config.
