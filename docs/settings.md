# Settings

Open the settings with the gear at the bottom of the left sidebar. Tyto keeps them in `~/.config/tyto/settings.toml`, or in `$XDG_CONFIG_HOME/tyto/settings.toml` when that is set.

```toml
[appearance]
theme = "system" # "system", "light" or "dark"
```

You can also write the file yourself. Tyto reads it when it starts, and changes only the values you change in the app, so your comments stay.

## With Nix

Home Manager can write the same file:

```nix
xdg.configFile."tyto/settings.toml".source =
  (pkgs.formats.toml { }).generate "tyto-settings" {
    appearance.theme = "dark";
  };
```

The file is then read-only. A change in the app lasts until you quit, and the settings page says so.
