{ pkgs, ... }:

{
  programs.niri.enable = true;

  # The niri keybinds (home/niri.nix) spawn these exact binaries.
  environment.systemPackages = [
    pkgs.alacritty
    pkgs.fuzzel
    pkgs.swaylock
    pkgs.playerctl
    pkgs.brightnessctl
    # Wayland clipboard (wl-copy/wl-paste); without it tools like `gh`
    # silently can't copy to the clipboard.
    pkgs.wl-clipboard
  ];
}
