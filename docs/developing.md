# Work on Tyto

What you build from a checkout is **Tyto Dev**. It runs beside the Tyto you use every day, and never touches its chats or settings.

| | Tyto | Tyto Dev |
|---|---|---|
| Icon | The owl at night | The owl in amber |
| In the window | | "Dev" at the bottom of the left sidebar |
| Command | `tyto` | `tyto-dev` |
| Settings | `~/.config/tyto` | `~/.config/tyto-dev` |
| Chats, and how the window was | `~/.local/state/tyto` | `~/.local/state/tyto-dev` |
| For macOS | `dev.dsqr.tyto` | `dev.dsqr.tyto.dev` |

```sh
nix develop -c blood run --dev tyto.main # seconds after a change, but slower and without the icon
nix run .#dev                            # the whole app, as fast as the real one
```

Both use the agents you have, signed in as you are. To start over, quit Tyto Dev and delete its two folders.

`app/edition.blood` says which one it is, and is `.Dev` unless Nix builds the package `tyto`. So a build that somebody forgets to mark is a harmless Tyto Dev. For something that isn't ready for everybody, ask `tyto.EDITION == .Dev`, and take that away when it is.
