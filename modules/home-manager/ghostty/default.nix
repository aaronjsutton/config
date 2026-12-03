{ inputs, ... }:
{
  xdg.configFile = {
    "ghostty" = {
      source = ./config;
      recursive = true;
    };
    "ghostty/themes/light" = {
      source = "${inputs.zenbones}/extras/ghostty/tokyobones_light";
    };
    "ghostty/themes/dark" = {
      source = "${inputs.zenbones}/extras/ghostty/tokyobones_dark";
    };
  };
}
