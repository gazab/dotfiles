{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    # ./nixflix.nix
    # ./nixflix-dns.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/niri.nix
    ../../modules/nixos/tailscale.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # thunderbolt.host_reset=0: avoids the default TBT reset knocking the eGPU
  # off PCIe before nvidia reinits on resume, which wedges the GPU.
  boot.kernelParams = [ "nvidia-drm.modeset=1" "thunderbolt.host_reset=0" ];

  networking.networkmanager.enable = true;
  # Required for gamemode's cpu/gpu-governor polkit rule to grant access.
  users.users.gazab.extraGroups = [ "networkmanager" "gamemode" ];

  allowedUnfreePackages = [ "vscode" "nvidia-x11" "nvidia-kernel-modules" "nvidia-settings" "unrar" "discord" ];
  environment.systemPackages = [ pkgs.vscode pkgs.discord ];

  # Without bolt, the eGPU's PCIe link stays unauthorized after hotplug.
  services.hardware.bolt.enable = true;
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="thunderbolt", ATTR{authorized}=="0", ATTR{authorized}="1"
    SUBSYSTEM=="power_supply", KERNEL=="BAT1", ATTR{charge_control_end_threshold}="80"
  '';

  services.input-remapper = {
    enable = true;
    enableUdevRules = true;
  };

  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.nvidia = {
    modesetting.enable = true;
    # Required to disable GSP firmware below; the open module mandates it.
    open = false;
    nvidiaSettings = true;
    # 595.x has reports of mid-session GPU hangs in WoW; 580 predates them.
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    # Keeps the eGPU's clocks from idling between frames over Thunderbolt.
    nvidiaPersistenced = true;
    # Preserves GPU video memory across suspend so it doesn't come back wedged.
    powerManagement.enable = true;
  };

  # S0ix power management; GSP firmware timing doesn't hold over Thunderbolt
  # latency, a known cause of Xid 13 Graphics Exceptions and resume hangs.
  boot.extraModprobeConfig = ''
    options nvidia NVreg_EnableS0ixPowerManagement=1 NVreg_EnableGpuFirmware=0
  '';

  # No disk swap; zram gives games headroom before OOM on this 14G machine.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  # Do not change after install; see `man configuration.nix`.
  system.stateVersion = "26.05";
}
