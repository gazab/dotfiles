{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/niri.nix
    ../../modules/nixos/android.nix
  ];
  
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Define your hostname.
  networking.hostName = "icarus"; 

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  environment.systemPackages = with pkgs; [
    teams-for-linux
    dotnetCorePackages.sdk_10_0
    azure-cli
  ];

  # Do not change after install; see `man configuration.nix`.
  system.stateVersion = "26.05";
}
