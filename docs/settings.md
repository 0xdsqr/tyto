# Settings

Open the settings with the gear at the bottom of the left sidebar. Tyto keeps them in `~/.config/tyto/settings.toml`, or in `$XDG_CONFIG_HOME/tyto/settings.toml` when that is set.

```toml
[appearance]
theme = "system" # "system", "light" or "dark"
zoom = 100       # percent, from 75 to 200

[terminal]
font = "" # such as "Menlo", or "" for SF Mono
font_size = 13 # points, from 8 to 32

[models]
favorites = [] # such as ["gpt-6.3-astra", "opus"]

[keyboard]
left_sidebar = "cmd+b"
right_sidebar = "cmd+opt+b"
new_terminal = "cmd+t"
terminal_right = "cmd+d"
terminal_below = "cmd+shift+d"
chat_terminals = "cmd+j"
close_terminal = "cmd+w"
zoom_in = "cmd+plus"
zoom_out = "cmd+minus"
```

You can also write the file yourself. Tyto reads it when it starts, and changes only the values you change in the app, so your comments stay. If something in it is wrong, the settings page says what, and Tyto uses the rest. It also leaves the file alone until you fix it, so changes in the app last until you quit.

## Favorite models

Point at a model in the panel that chooses one, and click its star. Favorites stand above the other models of their agent. In the file they are the ids that Codex and Claude give their models, such as `gpt-6.3-astra` and `opus`. One that they no longer have does nothing.

In the panel you can type to find a model, go up and down with the arrow keys, and choose with Return. Left and right change how long it thinks. These keys work only while the panel is open, and can't be changed.

## The font of terminals

Write the name of a font that your Mac has, as Font Book shows it. If it isn't there, the settings page says so and terminals use SF Mono. Prompts with special symbols need a font that has them, such as `JetBrainsMono Nerd Font`. The size grows with the zoom of the window too.

## Shortcuts

Click the keys of a shortcut on the Keyboard page and press others. Esc cancels, and ⌫ turns the shortcut off. A changed shortcut has an arrow that brings its usual keys back.

In the file, keys are `cmd`, then `opt` or `shift` if you want them, then one key, with a `+` between. `""` is off.

- The key is a character, `f1` to `f12`, or one of `plus`, `minus`, `space`, `tab`, `enter`, `escape`, `backspace`, `delete`, `insert`, `home`, `end`, `pageup`, `pagedown`, `left`, `right`, `up` and `down`.
- Name the key as it is without Shift: `cmd+shift+4`, not `cmd+$`. Plus and equals count as one key, with and without Shift.
- A shortcut needs `cmd`, and can't have `ctrl`, which is for the terminal.
- Keys that every Mac app or macOS itself uses can't be chosen, such as `cmd+c`, `cmd+q`, `cmd+space` and `cmd+shift+4`.
- `cmd+shift+w` closes the window, so it can't be chosen. `cmd+w` closes a terminal.
- `cmd+f` is for finding, so it can't be chosen.
- In a terminal, `cmd+c`, `cmd+v` and `cmd+f` copy, paste and find. All other keys without `cmd` go to what runs in it.
- Two shortcuts can't have the same keys. If you give one the usual keys of another, that other one is off until you choose keys for it.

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
    settings.terminal = {
      font = "JetBrainsMono Nerd Font";
      font_size = 15;
    };
    settings.keyboard.right_sidebar = "cmd+shift+b";
    settings.models.favorites = [ "gpt-6.3-astra" ];
  };
}
```

`settings` takes everything the file does. Nix then owns the file and it is read-only: a change in the app lasts until you quit, and the settings page says so. Leave `settings` out to choose them in the app.

## What Tyto remembers

The size of the sidebars and of the terminals beside a chat, and which are open, are not settings. Tyto keeps them in `~/.local/state/tyto/window.toml`, or in `$XDG_STATE_HOME/tyto/window.toml`. Nix doesn't touch that file, and you can delete it to start over.
