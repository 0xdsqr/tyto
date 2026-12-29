# Tyto

One native Mac window for terminals and coding agents, in Blood, packaged with Nix.

## Commands

Run these in `nix develop`. Blood finds the workspace from any folder, except that `build` wants the entry.

```sh
blood check                       # types and ownership
blood lint                        # must have 0 findings
blood test                        # -k NAME for one
blood build tyto.main -o result-dev
nix build                         # the app, linted and tested, in result/Applications
nix flake check                   # everything, before you push
nix fmt                           # Nix files
```

## Layout

- `app/` is the app. `main.blood` runs it, `app.blood` holds its state and what each message does to it, and `view.blood` draws it. `sidebar.blood` and `zoom.blood` hold their own rules. `settings.blood` reads and writes the settings file, and `settings_view.blood` draws the page. Tests sit beside the code in `*_tests.blood`.
- `app/shortcuts.blood` lists every keyboard shortcut. To add one, add a line there. Use `cmd`: it is Command on a Mac and Control on Linux. Leave the Mac's Control key to the terminal.
- `app/theme.blood` has every colour, for light and dark. Take colours from the `Palette` there, and draw controls with `controls.blood`: the ones in `ui.kit` can't change their colours.
- `docs/settings.md` lists every setting. A setting works from the app and from the file, so that Nix can set it too.
- `libs/` doesn't exist yet. Make a package there only when a second one needs the code.
- `docs/assets/icon.svg` is the logo. Nix makes the Mac icon from it.
- `nix/` has the packages, the dev shell and the formatter. `flake.nix` only wires them together.

## Rules

- **Look before you write.** Search Blood's own packages first: `blood pkg search`, `blood map --sig` and `blood guide`. Add them with `blood pkg add NAME`.
- **Follow Blood's [style guide](https://github.com/anomalyco/blood/blob/HEAD/docs/style.md).** Only `main` and tests wire services with `provide`.
- **State goes one way.** Input becomes a `Msg`, `update` changes `App`, `draw` only reads it.
- **Nothing fake.** Add a thing to the window when it works.
- **Test without a window.** Use `ui.Scene` with `ui.Window.headless`, as `view_tests.blood` does. Don't automate the screen.
- **Nix is how it's built.** Don't rely on anything installed on the machine.
- This repo is public. Keep personal paths, chats and keys out of it.

## Updating

- **Blood:** change the version and hashes in `nix/packages/blood.nix` and `toolchain` in `workspace.blood`, then run `blood rewrite --to X.Y.Z` and `blood pkg lock`.
- **Packages:** after `package.lock` changes, update `outputHash` in `nix/packages/tyto.nix`. The comment there says how.
