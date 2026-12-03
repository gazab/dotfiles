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
  # thunderbolt.host_reset=0: on resume, the kernel's default TBT host
  # reset knocks the eGPU off the PCIe link before nvidia can reinit it,
  # causing "nvidia-modeset: Error while waiting for GPU progress" and a
  # wedged GPU that needs a hard reboot.
  boot.kernelParams = [ "nvidia-drm.modeset=1" "thunderbolt.host_reset=0" ];

  networking.networkmanager.enable = true;
  # gamemode's cpu/gpu-governor polkit rule only grants to this group;
  # without it cpugovctl silently fails and the governor never switches.
  users.users.gazab.extraGroups = [ "networkmanager" "gamemode" ];

  allowedUnfreePackages = [ "vscode" "nvidia-x11" "nvidia-kernel-modules" "nvidia-settings" "unrar" "discord" ];
  environment.systemPackages = [ pkgs.vscode pkgs.discord ];

  # bolt manages Thunderbolt device authorization; without it the eGPU's
  # PCIe link stays unauthorized and never shows up after hotplug.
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
    # closed/proprietary module: required to actually disable GSP firmware
    # below (the open module mandates GSP and ignores the option otherwise).
    open = false;
    nvidiaSettings = true;
    # pinned to the 580 production branch: 595.x has reports of mid-session
    # VK_ERROR_DEVICE_LOST/GPU hangs during GPU-intensive scenes (observed
    # in WoW, confirmed via gx.log DeviceLost + DXVK device-lost, no kernel
    # Oops) that this branch predates.
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    # keeps the eGPU's clocks from idling down between frames over
    # Thunderbolt; without this the driver re-inits state on every wake.
    nvidiaPersistenced = true;
    # wires up nvidia-suspend/resume/hibernate systemd services and sets
    # NVreg_PreserveVideoMemoryAllocations=1, so GPU state actually
    # survives a suspend instead of coming back wedged.
    powerManagement.enable = true;
  };

  # S0ix-based runtime power management for the GPU; reported to help with
  # the same post-resume "waiting for GPU progress" hang on eGPU setups.
  # GSP firmware offloads scheduling to an onboard microcontroller whose
  # timing assumptions don't hold over the added latency of a Thunderbolt
  # eGPU link; a known cause of Xid 13 Graphics Exceptions under load.
  boot.extraModprobeConfig = ''
    options nvidia NVreg_EnableS0ixPowerManagement=1 NVreg_EnableGpuFirmware=0
  '';

  # No disk swap is configured; zram gives Steam/games headroom before the
  # OOM killer steps in, since 14G RAM alone gets exhausted by modern games.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  # Do not change after install; see `man configuration.nix`.
  system.stateVersion = "26.05";
}
