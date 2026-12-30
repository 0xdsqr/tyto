# The Home Manager module, `programs.tyto`.
{ self }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.tyto;
  toml = pkgs.formats.toml { };
in
{
  options.programs.tyto = {
    enable = lib.mkEnableOption "Tyto, a window for terminals and coding agents";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "tyto.packages.\${system}.default";
      description = "The Tyto package to install.";
    };

    settings = lib.mkOption {
      inherit (toml) type;
      default = { };
      example = {
        appearance = {
          theme = "dark";
          zoom = 110;
        };
        terminal.font = "JetBrainsMono Nerd Font";
      };
      description = ''
        What to put in {file}`~/.config/tyto/settings.toml`. docs/settings.md in Tyto's
        repository lists every setting. Leave this empty to choose the settings in the app.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
    xdg.configFile."tyto/settings.toml" = lib.mkIf (cfg.settings != { }) {
      source = toml.generate "tyto-settings.toml" cfg.settings;
    };
  };
}
