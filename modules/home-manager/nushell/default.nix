{
  config,
  lib,
  pkgs-unstable,
  ...
}:
{
  programs.nushell = {
    enable = true;
    package = pkgs-unstable.nushell;
    extraConfig =
      lib.concatMapStrings builtins.readFile [
        ./theme.nu
        ./prompt.nu
        ./vz.nu
      ];
    settings = {
      completions.algorithm = "fuzzy";
      show_banner = false;
      edit_mode = "vi";
      highlight_resolved_externals = true;
      table.index_mode = "auto";
      table.mode = "single";
    };
  };

  home.shell.enableNushellIntegration = true;
}
