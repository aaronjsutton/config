{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:
{
  imports = [
    ./btop
    ./carapace
    ./claude
    ./delta
    ./eza
    ./fzf
    ./git
    ./jujutsu
    ./nh
    ./nushell
    ./nvim
    ./shadowenv
    ./zoxide
    ./zsh
  ];

  programs.home-manager.enable = true;
  programs.shadowenv = {
    enable = true;
    package = pkgs-unstable.shadowenv;
  };

  home = {
    stateVersion = "25.05";
    packages =
      builtins.attrValues {
        inherit (pkgs.luaPackages)
          tree-sitter-cli
          ;
        inherit (pkgs)
          gh
          jq
          just
          nil
          ripgrep
          rsync
          tmux
          ;
      }
      ++ lib.optionals pkgs.stdenv.isLinux [ pkgs.ghostty.terminfo ];

    sessionVariables = {
      EDITOR = "nvim";
    }
    // lib.optionalAttrs pkgs.stdenv.isDarwin {
      HOMEBREW_NO_AUTO_UPDATE = "1";
      HOMEBREW_NO_ENV_HINTS = "1";
    }
    // lib.optionalAttrs pkgs.stdenv.isLinux {
      TERMINFO_DIRS = "${config.home.profileDirectory}/share/terminfo:$TERMINFO_DIRS\${TERMINFO_DIRS:+:}/etc/terminfo:/lib/terminfo:/usr/share/terminfo";
    };
  };

  xdg.enable = true;
}
