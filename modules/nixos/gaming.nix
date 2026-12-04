{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  programs.gamescope.enable = true;

  environment.systemPackages = [ pkgs.protonup-qt ];

  # Bumps CPU/GPU perf only while a game runs, instead of system-wide.
  programs.gamemode.enable = true;

  # polkit only reads /etc/polkit-1/rules.d, not the package's store path.
  environment.etc."polkit-1/rules.d/46-gamemode.rules".source =
    "${pkgs.gamemode}/share/polkit-1/rules.d/gamemode.rules";

  allowedUnfreePackages = [ "steam" "steam-unwrapped" ];
}
