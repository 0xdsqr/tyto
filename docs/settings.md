# Settings

Open the settings with the gear at the bottom of the left sidebar. Tyto keeps them in `~/.config/tyto/settings.toml`, or in `$XDG_CONFIG_HOME/tyto/settings.toml` when that is set.

```toml
[appearance]
theme = "system" # "system", "light" or "dark"
zoom = 100       # percent, from 75 to 200
```

You can also write the file yourself. Tyto reads it when it starts, and changes only the values you change in the app, so your comments stay. If something in it is wrong, the settings page says where, and Tyto leaves the file alone.

## With Nix

Add Tyto to the inputs of your flake, and its module to Home Manager:

```nix
{
  inputs.tyto.url = "github:0xdsqr/tyto";
}
```

```nix
{ inputs, ... }:
{
  imports = [ inputs.tyto.homeModules.default ];

  programs.tyto = {
    enable = true;
    settings.appearance = {
      theme = "dark";
      zoom = 110;
    };
  };
}
```

`settings` takes everything the file does. Nix then owns the file and it is read-only: a change in the app lasts until you quit, and the settings page says so. Leave `settings` out to choose them in the app.

## What Tyto remembers

The width of the sidebars, and which are open, are not settings. Tyto keeps them in `~/.local/state/tyto/window.toml`, or in `$XDG_STATE_HOME/tyto/window.toml`. Nix doesn't touch that file, and you can delete it to start over.
