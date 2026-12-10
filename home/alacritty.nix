{ ... }:

let
  # Nix has no \uXXXX string escape, so ESC (0x1B) is round-tripped through
  # JSON. Indented-string quoting keeps the escape sequence literal.
  esc = builtins.fromJSON ''"\u001b"'';
in
{
  programs.alacritty = {
    enable = true;

    settings = {
      # Send ESC+CR rather than a bare CR, so TUIs that read it (claude-code,
      # enabled in ./cli.nix) treat Shift+Return as "insert a newline" instead
      # of "submit". This was the sole contents of the previously hand-written
      # ~/.config/alacritty/alacritty.toml.
      keyboard.bindings = [
        {
          key = "Return";
          mods = "Shift";
          chars = "${esc}\r";
        }
      ];
    };
  };
}
