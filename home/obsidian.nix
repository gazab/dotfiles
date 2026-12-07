{ lib, ... }:

{
  # Point Obsidian at the single notes vault on first launch. Obsidian
  # rewrites this file on every open/close (window geometry, last-opened
  # timestamp), so it's seeded once rather than symlinked from the Nix
  # store -- `home-manager switch` never touches it again after the first
  # run. Git sync for the vault's own content lives in the vault itself
  # (the obsidian-git plugin, committed alongside the notes repo), not here.
  home.activation.obsidianVault = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    OBSIDIAN_CONFIG="$HOME/.config/obsidian/obsidian.json"
    if [[ ! -e "$OBSIDIAN_CONFIG" ]]; then
      mkdir -p "$(dirname "$OBSIDIAN_CONFIG")"
      cat > "$OBSIDIAN_CONFIG" <<JSON
{
  "vaults": {
    "notes": {
      "path": "$HOME/repos/notes",
      "ts": 0,
      "open": true
    }
  }
}
JSON
    fi
  '';
}
