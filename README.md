<h1 align="center">Tyto</h1>

<p align="center">
  <img src="docs/assets/icon.svg" alt="A horned owl with heavy eyelids" width="200">
</p>

<p align="center">
  One native Mac window for your terminals and coding agents.<br>
  It runs the Codex and Claude Code you already have, and is written in <a href="https://github.com/anomalyco/blood">Blood</a>.
</p>

> [!WARNING]
> **Tyto is pre-alpha.** It's for playing around, and for seeing how fast an app like this can be. Expect things to break and change, and don't depend on it for work yet. Agents can read files, but not change them.

![A chat with Claude about slow typing, beside a terminal. The sidebar lists other chats, and one of them has three subagents at work.](docs/assets/chat.png)

| | |
|---|---|
| ![A new chat, with the owl looking over the box where you write](docs/assets/start.png) | ![A chat with Codex in the light theme, with a table and a command to copy](docs/assets/light.png) |

## Install

On a Mac with Apple silicon, macOS 15 or newer, and [Nix](https://nixos.org/download):

```sh
nix run github:0xdsqr/tyto
```

The [install guide](docs/install.md) has the other ways, and how to set up Tyto with Home Manager. The rest is in the [docs](docs/README.md).

## License

[MIT](LICENSE)
