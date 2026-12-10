{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user.name = "Gustav Tonér";
      user.email = "gustav.toner@gmail.com";
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      alias = {
        a = "add";
        aa = "add --all";
        ci = "commit";
        ca = "commit --amend";
        can = "commit --amend --no-edit";
        cl = "clone";
        cm = "commit -m";
        co = "checkout";
        lol = "log --graph --decorate --pretty=oneline --abbrev-commit";
        lola = "log --graph --decorate --pretty=oneline --abbrev-commit --all";
        rbi = "rebase -i";
        st = "status";
        web = "!gh browse";
      };
    };
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "GitHub";
      italic-text = "always";
    };
  };

  programs.gh = {
    enable = true;
    extensions = [ pkgs.gh-s ];
  };

  # home-manager's gh module always symlinks config.yml into the read-only
  # Nix store, which breaks `gh auth login` (it writes to config.yml at the
  # end of the flow). Leave config.yml unmanaged so gh owns it as a normal
  # mutable file; aliases are set once via `gh alias set`.
  xdg.configFile."gh/config.yml".enable = false;

  programs.fish = {
    enable = true;
    shellAliases = {
      k = "kubectl";
      ks = "switcher";
      kn = "switcher ns";
    };
  };

  programs.starship = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ./starship.toml);
  };

  # Comes from nixpkgs-unstable via modules/nixos/overlays.nix: claude-code
  # ships several releases a week and nixos-26.05 does not backport them, and
  # the Nix package is immutable so its built-in self-update cannot help.
  programs.claude-code.enable = true;

  home.file.".kube/switch-config.yaml".source = ./switch-config.yaml;
}
