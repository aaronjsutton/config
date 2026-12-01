{ pkgs, inputs, ... }: {

  programs.neovim = {
    enable = true;
    package = inputs.neovim-nightly-overlay.checks.${pkgs.stdenv.hostPlatform.system}.neovim;
    withPython3 = false;
    withRuby = false;
  };

  xdg.configFile."nvim" = {
    source = ./config;
    recursive = true;
  };
}
