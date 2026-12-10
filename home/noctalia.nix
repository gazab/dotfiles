{ inputs, pkgs, ... }:

{
  imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = {
    enable = true;
    systemd.enable = true;

    # pactl is needed by the Audio Switcher plugin; bluetoothctl/sleep are already on PATH.
    extraPackages = [ pkgs.pulseaudio ];

    # Rendered to ~/.config/noctalia/config.toml and checked at build time with
    # `noctalia config validate`, so a bad key fails the rebuild instead of
    # being silently dropped at runtime.
    #
    # Layering matters here: noctalia merges built-in defaults, then this file,
    # then ~/.local/state/noctalia/settings.toml, which the Settings GUI writes.
    # The state file loads last and wins, so a value changed in the GUI shadows
    # the one below until that key is removed from settings.toml.
    settings = {
      plugins = {
        enabled = [ "blackbartblues/audio-switcher" ];
        source = [
          {
            name = "official";
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
            enabled = true;
          }
          {
            name = "community";
            kind = "path";
            location = "${inputs.noctalia-community-plugins}";
            enabled = true;
          }
        ];
      };

      # "default" is the built-in bar id (bar.order lists the active bars).
      # The three widget lists are spelled out in full rather than overriding
      # just the one that differs, so the layout can't drift when upstream
      # changes its own defaults.
      bar.default = {
        position = "top";
        thickness = 34;
        start = [ "launcher" "wallpaper" "workspaces" ];
        center = [ "clock" "screenshot" ];
        end = [
          "media"
          "tray"
          "notifications"
          "clipboard"
          "network"
          "bluetooth"
          "volume"
          "blackbartblues/audio-switcher:widget"
          "brightness"
          "battery"
          "control-center"
          "session"
        ];
      };

      # source = "wallpaper" generates the palette from the active wallpaper,
      # which leaves builtin/community_palette inert until source is switched
      # to "builtin"/"community"; they're kept as the fallback choice.
      theme = {
        mode = "dark";
        source = "wallpaper";
        wallpaper_scheme = "m3-content";
        builtin = "Noctalia";
        community_palette = "Oxocarbon";
        # Renders ~/.config/niri/noctalia.kdl from the live palette, which
        # niri picks up via the absolute include in ./niri-config.kdl. noctalia
        # also tries to add that include to config.kdl itself and will warn that
        # it cannot, since Nix owns that file as a read-only symlink; the include
        # is declared in niri-config.kdl instead, so the warning is expected.
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [ "niri" ];
        };
      };

      # Empty directory would fall back to XDG_PICTURES_DIR, i.e. ~/Pictures
      # itself, mixing captures in with wallpapers; this matches the path
      # niri's own screenshot-path uses. "~" is expanded by noctalia.
      shell.screenshot.directory = "~/Pictures/Screenshots";

      # A blurred, tinted copy of the wallpaper on its own layer-shell surface,
      # which the ^noctalia-backdrop layer-rule in ./niri-config.kdl places in
      # niri's overview backdrop. Both intensities accept 0.0 for a sharp,
      # untinted copy. Off by default; when on, the surface and its wallpaper
      # textures stay resident in GPU memory for the shell's lifetime.
      backdrop = {
        enabled = true;
        blur_intensity = 0.5;
        tint_intensity = 0.3;
      };

      # Per-widget options live under [widget.<name>] and apply wherever that
      # widget appears in the bar, e.g.:
      # widget.clock.format = "{:%H:%M}";
      # widget.tray.drawer = true;
    };
  };
}
