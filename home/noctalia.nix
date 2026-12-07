{ inputs, pkgs, ... }:

{
  imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = {
    enable = true;
    systemd.enable = true;

    # pactl is needed by the Audio Switcher plugin; bluetoothctl/sleep are already on PATH.
    extraPackages = [ pkgs.pulseaudio ];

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

      bar.default.end = [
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
  };
}
