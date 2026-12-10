{ inputs, ... }:

{
  # Packages pulled from nixpkgs-unstable because the nixos-26.05 branch does
  # not track their release pace. Overlaying rather than overriding a module's
  # `package` keeps pkgs.<name> meaning "the version we actually want", so
  # anything referencing it agrees.
  #
  # `inherit (prev) config` is load-bearing: a second nixpkgs instance gets its
  # own default config, which refuses unfree packages regardless of
  # ./unfree.nix. Passing the parent's config through carries the
  # allowUnfreePredicate along with it.
  nixpkgs.overlays = [
    (final: prev: {
      claude-code =
        (import inputs.nixpkgs-unstable {
          inherit (prev.stdenv.hostPlatform) system;
          inherit (prev) config;
        }).claude-code;
    })
  ];
}
