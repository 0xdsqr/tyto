# Tyto

One native Mac window for terminals and coding agents, in Blood, packaged with Nix.

## Commands

Run these in `nix develop`. Blood finds the workspace from any folder, except that `build` wants the entry.

```sh
blood check                       # types and ownership
blood lint                        # must have 0 findings
blood test                        # -k NAME for one
blood run --dev tyto.main         # Tyto Dev in seconds, without its icon
nix run .#dev                     # Tyto Dev, which has its own chats and settings
nix build                         # Tyto itself, in result/Applications
nix flake check                   # everything, before you push
nix fmt                           # Nix files, scripts and workflows
nix run .#release -- --dry-run    # what the next release would be
```

## Design

Read `docs/architecture.md` before you add a part, `docs/design.md` before you change how something looks, and `docs/agents.md` before you touch how Tyto talks with an agent. `docs/README.md` lists all pages. Keep them true: change them in the same commit as the code.

## Layout

- `app/` is the app. `main.blood` runs it, `app.blood` holds its state and what each message does to it, and `view.blood` draws it. Tests sit beside the code in `*_tests.blood`.
- `app/shortcuts.blood` lists every keyboard shortcut. To add one, add it to `Shortcut` and a line to the table, and it shows up in the settings and the file too, where people can change its keys. A button for it is a `shortcut_button`, which has the keys in its tip. Add it to `docs/settings.md`. Use `cmd`: it is Command on a Mac and Control on Linux. Leave the Mac's Control key to the terminal. `app/keys.blood` says how keys are written, and which ones macOS keeps.
- `app/edition.blood` says whether this is Tyto or Tyto Dev: `docs/developing.md`. Never start a Tyto that you built with the chats of the one people use.
- `app/settings.blood` holds the settings. To add one, add a field, a `Setting` with its name in the file, how to read and write it, a control in `settings_view.blood`, and a line in `docs/settings.md`. Every setting works from the app, the file and Nix.
- `app/state.blood` holds what Tyto remembers by itself, such as the width of a sidebar. That is not a setting.
- `app/theme.blood` has every colour, for light and dark. Take colours from the `Palette` there, and draw controls with `controls.blood`: the ones in `ui.kit` can't change their colours. Draw every symbol with `icon` or `small_icon` there, so that all have one size and line up.
- `app/items.blood` holds the list in the sidebar, of chats and terminals, and `items_view.blood` draws it. What both can do, such as being renamed and settled, is there.
- `app/chats.blood` holds the chats that the window shows, and turns clicks into orders. `chat_view.blood` draws the open chat. `markdown.blood` splits an answer into passages, `code_colors.blood` colours the code in it, `text_lines.blood` breaks those into lines, and `chat_layout.blood` gives each its place, with `table_layout.blood` for tables, so that `selection.blood` can tell which letters are chosen. A new kind of row gets its height there. `reader.blood` scrolls, with `scroll_bar.blood` beside the chat, and `clock.blood` says when something was said.
- `app/composer.blood` draws the box to write in, with `model_picker.blood` for the panel to choose from and `picker.blood` for what that lists. `segments.blood` is a few choices side by side. `marks.blood` has the marks of Codex, Claude and terminals. `editor.blood` is the text in it, on `ui.doc`, and doesn't draw. `editor_view.blood` measures and draws it. Use `ui.TextField` for one line, and this for more.
- `app/terminals.blood` holds the terminals: Blood's emulator for each, and the panels of a chat, one below it and one to its right. `terminal_view.blood` draws them and takes their keys, `terminal_face.blood` finds their font, and `terminal_host.blood` is what `main` does for them after each frame.
- `libs/engine/` owns the chats and the shells: it saves the chats in SQLite, runs Codex and Claude, and runs a shell for each terminal (`terminals.blood`, `shell.blood`). The window sends it an `Order` and shows its `News`. It can't draw or wait. `codex.blood` and `claude.blood` only turn bytes into events, so they are tested without the programs. `process.blood` runs a program, and `claudes.blood` decides which chat has which `claude`. What both agents share is in `agent.blood` and `lines.blood`, `handover.blood` tells one what was said to the other, and `asking.blood` is the tool with which one asks the other.
- `libs/` is for code that has to work without the window, or that more than one package needs. Each package lists the `caps` it uses, and no more. Everything else goes in `app/`.
- `docs/assets/icon.svg` is the logo. Nix makes the Mac icon from it.
- `nix/` has the packages, the dev shell, the formatter, the release tool and the Home Manager module. `.github/workflows/` only runs what is there: `docs/releasing.md`. `flake.nix` only wires them together.

## Rules

- **Look before you write.** Search Blood's own packages first: `blood pkg search`, `blood map --sig` and `blood guide`. Add them with `blood pkg add NAME`.
- **Follow Blood's [style guide](https://github.com/anomalyco/blood/blob/HEAD/docs/style.md).** Only `main` and tests wire services with `provide`.
- **State goes one way.** Input becomes a `Msg`, `update` changes `App`, `draw` only reads it.
- **Nothing fake.** Add a thing to the window when it works.
- **Test without a window.** Use `ui.Scene` with `ui.Window.headless`, as `view_tests.blood` does. Don't automate the screen.
- **Nix is how it's built.** Don't rely on anything installed on the machine.
- This repo is public. Keep personal paths, chats and keys out of it.
- Credit what comes from others in `docs/credits.md`, in the same commit.

- **Commits are the release notes.** Write them as [conventional commits](https://www.conventionalcommits.org), and a `feat` or `fix` for whoever uses Tyto. Never change the version by hand.

## Updating

- **Blood:** change the version and hashes in `nix/packages/blood.nix` and `toolchain` in `workspace.blood`, then run `blood pkg update` and `blood rewrite --to X.Y.Z`. Read its `UPGRADE.md` for what changes without an error. Tests run with motion off, so use `scene.prefer(.Full)` for what glides.
- **Packages:** after `package.lock` changes, update `outputHash` in `nix/packages/blood-packages.nix`, as the comment there says. With the old hash, Nix silently builds with the old packages.
