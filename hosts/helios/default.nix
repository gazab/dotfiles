{ config, pkgs, ... }:

let
  # Unbinds the eGPU's NVIDIA PCI functions before a physical unplug;
  # removing a live PCIe device otherwise wedges the GPU or hangs the
  # Thunderbolt controller (see the Xid 13 / resume-hang notes below).
  egpu-eject = pkgs.writeShellApplication {
    name = "egpu-eject";
    runtimeInputs = [ pkgs.pciutils pkgs.psmisc ];
    text = ''
      if [ "$(id -u)" -ne 0 ]; then
        exec sudo "$0" "$@"
      fi

      mapfile -t pci_addrs < <(lspci -D -d 10de: | cut -d' ' -f1)
      if [ "''${#pci_addrs[@]}" -eq 0 ]; then
        echo "No NVIDIA eGPU detected; nothing to eject." >&2
        exit 1
      fi

      systemctl stop nvidia-persistenced.service 2>/dev/null || true

      if compgen -G "/dev/nvidia[0-9]*" > /dev/null && fuser /dev/nvidia[0-9]* 2>/dev/null; then
        echo "eGPU is still in use by the process(es) above; close them and try again." >&2
        exit 1
      fi

      for addr in "''${pci_addrs[@]}"; do
        echo "Removing $addr"
        echo 1 > "/sys/bus/pci/devices/$addr/remove"
      done

      echo "eGPU removed from the kernel. It is now safe to unplug the Thunderbolt cable."
    '';
  };
in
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
  environment.systemPackages = [ pkgs.vscode pkgs.discord egpu-eject ];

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
