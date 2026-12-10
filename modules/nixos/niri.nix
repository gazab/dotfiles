{ pkgs, ... }:

{
  programs.niri.enable = true;

  # The niri keybinds (home/niri.nix) spawn these exact binaries. alacritty is
  # not here: home-manager installs it alongside its config (home/alacritty.nix)
  # into the user profile, which is on the session PATH niri spawns through.
  environment.systemPackages = [
    pkgs.fuzzel
    pkgs.swaylock
    pkgs.playerctl
    pkgs.brightnessctl
    # Wayland clipboard (wl-copy/wl-paste); without it tools like `gh`
    # silently can't copy to the clipboard.
    pkgs.wl-clipboard
  ];
}
