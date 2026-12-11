{ pkgs, lib, inputs, ... }:

{
  # Imported only by the graphical hosts (helios, icarus), not the WSL one.
  environment.systemPackages = [
    pkgs.vscode
    # orca: agent development environment, from the llm-agents.nix flake since
    # nixpkgs has no package for it. MIT, so no allowedUnfreePackages entry.
    #
    # hiPrio because GNOME ships an unrelated screen reader also called orca,
    # which claims bin/orca too. Without an explicit priority buildEnv resolves
    # that collision silently, by list order, and could flip either way.
    (lib.hiPrio inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.orca)
  ];

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.xserver.xkb = {
    layout = "se";
    variant = "";
  };
  console.keyMap = "sv-latin1";

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  programs.firefox.enable = true;
}
