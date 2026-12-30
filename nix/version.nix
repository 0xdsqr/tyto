# Tyto's version. The app has it in its code, so this reads it from there.
builtins.head (
  builtins.match ".*VERSION: str = \"([^\"]+)\".*" (builtins.readFile ../libs/engine/version.blood)
)
