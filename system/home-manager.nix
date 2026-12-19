{ config, pkgs, ... }:
{
  # Setup dotfiles via home-manager
  home-manager.users."alexmalder" = { pkgs, config, ... }: {
    nixpkgs.config.allowUnfree = true;
    gtk = {
      enable = true;
      theme = {
        package = pkgs.flat-remix-gtk;
        name = "Flat-Remix-GTK-White-Darkest";
      };
    };
    home.stateVersion = "26.05";
    xdg.configFile = {
      "nvim" = {
        source = ../dotfiles/config/nvim;
        recursive = true;
      };
      "tmux" = {
        source = ../dotfiles/config/tmux;
        recursive = true;
      };
      "qutebrowser/config.py".source = ../dotfiles/config/qutebrowser/config.py;
      "kitty/kitty.conf".source = ../dotfiles/config/kitty/kitty.conf;
      "i3/config".source = ../dotfiles/config/i3/config;
      "i3status/config".source = ../dotfiles/config/i3status/config;
      "rofi/config.rasi".source = ../dotfiles/config/rofi/config.rasi;
      "picom/picom.conf".source = ../dotfiles/config/picom/picom.conf;
      "dunst/dunstrc".source = ../dotfiles/config/dunst/dunstrc;
    };
    home.file = {
      ".zshrc".source = ../dotfiles/.zshrc;
      ".local/bin" = {
        source = ../dotfiles/bin;
        recursive = true;
      };
    };
    home.pointerCursor = {
      gtk.enable = true;
      x11.enable = true; # Enable if using X11
      package = pkgs.apple-cursor;
      name = "macOS";
      size = 32;
    };
  };
}
