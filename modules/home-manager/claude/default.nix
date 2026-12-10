{
  config,
  lib,
  pkgs-unstable,
  ...
}:
let
  cfg = config.programs.claude-code;
  entries =
    dir: f:
    lib.optionalAttrs (builtins.pathExists dir) (
      lib.mapAttrs' (name: _: f name) (builtins.readDir dir)
    );
in
{
  programs.claude-code = {
    enable = true;
    package = pkgs-unstable.claude-code;

    settings = {
      theme = "auto";
      awaySummaryEnabled = false;
      spinnerTipsEnabled = false;
      attribution = {
        commit = "";
        pr = "";
      };
    };

    context = lib.mkDefault ./CLAUDE.md;
    agents = entries ./agents (
      name: lib.nameValuePair (lib.removeSuffix ".md" name) (./agents + "/${name}")
    );
    skills = entries ./skills (name: lib.nameValuePair name (./skills + "/${name}"));
  };

  home.file = lib.mkIf (builtins.pathExists ./keybindings.json) {
    "${cfg.configDir}/keybindings.json".source = ./keybindings.json;
  };
}
