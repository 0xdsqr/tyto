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

Tyto needs a Mac with Apple silicon and macOS 15 or newer. You can let your agent do it:

```text
Install Tyto on this Mac: https://raw.githubusercontent.com/0xdsqr/tyto/main/docs/install.md
```

**With Nix**, try it or keep it:

```sh
nix run github:0xdsqr/tyto
nix profile install github:0xdsqr/tyto
```

**Without Nix**, get the [latest release](https://github.com/0xdsqr/tyto/releases/latest):

```sh
curl -fL https://github.com/0xdsqr/tyto/releases/latest/download/Tyto-macos-arm64.zip -o /tmp/tyto.zip
ditto -x -k /tmp/tyto.zip /Applications && open /Applications/Tyto.app
```

**In your config**, with Home Manager and `inputs.tyto.url = "github:0xdsqr/tyto"`:

```nix
{
  imports = [ inputs.tyto.homeModules.default ];

  programs.tyto = {
    enable = true;
    settings.appearance.theme = "dark";
  };
}
```

More: [install guide](docs/install.md), [all settings](docs/settings.md), [docs](docs/README.md), [work on Tyto](docs/developing.md). Stuck? [Open an issue](https://github.com/0xdsqr/tyto/issues).

## License

[MIT](LICENSE)
