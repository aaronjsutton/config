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
    extraConfig = lib.concatMapStrings builtins.readFile [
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
    environmentVariables.LS_COLORS = lib.concatStringsSep ":" [
      "rs=0"
      "no=0"
      "fi=0"
      "di=36"
      "ln=35"
      "or=4;31"
      "mi=4;31"
      "ex=1"
      "pi=33"
      "so=33"
      "bd=1;33"
      "cd=1;33"
      "su=1;4"
      "sg=1;4"
      "tw=4;36"
      "ow=4;36"
      "st=36"
      "*~=97"
      "*.bak=97"
      "*.swp=97"
      "*.tmp=97"
      "*.orig=97"
      "*.lock=97"
    ];
  };

  home.shell.enableNushellIntegration = true;
}
