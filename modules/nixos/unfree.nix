{ config, lib, ... }:

{
  options.allowedUnfreePackages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Names of unfree packages that may be installed.";
  };

  options.allowedUnfreePredicates = lib.mkOption {
    type = lib.types.listOf (lib.types.functionTo lib.types.bool);
    default = [ ];
    description = ''
      Tests that may allow an unfree package the name list cannot express, such
      as an SDK whose components and download archives each carry a name of
      their own, too generic to allow one by one.
    '';
  };

  config = {
    allowedUnfreePackages = [ "claude-code" "obsidian" "slack" "vscode" ];

    nixpkgs.config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) config.allowedUnfreePackages
      || lib.any (predicate: predicate pkg) config.allowedUnfreePredicates;
  };
}
