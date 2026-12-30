# Install Tyto

Tyto runs on Macs with Apple silicon and macOS 15 or newer. To chat, you also need [Codex](https://github.com/openai/codex) or [Claude Code](https://code.claude.com/docs), signed in as you use it in a terminal.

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

That is the newest commit. Add a version to get exactly that one, such as `github:0xdsqr/tyto/v0.1.0`. With Home Manager, use the module: [Settings](settings.md#with-nix) says how.

Nix builds Tyto on your Mac, which takes a minute or two the first time.

## Without Nix

Until the first release, there is only the way with Nix.

1. Download [Tyto-macos-arm64.zip](https://github.com/0xdsqr/tyto/releases/latest/download/Tyto-macos-arm64.zip) and open it.
2. Move Tyto to your Applications folder, and open it there.
3. If a browser downloaded it, macOS says that it can't check Tyto. Open System Settings, then Privacy & Security, and click Open Anyway. It only asks once for each version. Browsers mark what they download, and macOS checks marked apps with Apple. `curl` and Nix don't mark anything, so it doesn't ask there.

A newer version replaces the app. Your chats and settings are somewhere else, and stay.

To be sure that GitHub built your download from this repository:

```sh
gh attestation verify Tyto-macos-arm64.zip --repo 0xdsqr/tyto
```

`SHA256SUMS` in each release has the checksums.
