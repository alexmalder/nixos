{ config, pkgs, ... }:
{
  # Setup dotfiles via home-manager
  home-manager.users."alexmalder" = { pkgs, config, ... }: {
    nixpkgs.config.allowUnfree = true;
    gtk = {
      enable = true;
      theme = {
        package = pkgs.orchis-theme;
        name = "Orchis-Red-Dark";
      };
      iconTheme = {
        package = pkgs.fluent-icon-theme;
        name = "Fluent-dark";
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
      "rofi/config.rasi".source = ../dotfiles/config/rofi/config.rasi;
      "picom/picom.conf".source = ../dotfiles/config/picom/picom.conf;
      "dunst/dunstrc".source = ../dotfiles/config/dunst/dunstrc;
    };
    home.file = {
      ".zshrc".source = ../dotfiles/.zshrc;
      ".imwheelrc".source = ../dotfiles/.imwheelrc;
      ".local/bin" = {
        source = ../dotfiles/bin;
        recursive = true;
      };
    };
    home.pointerCursor = {
      gtk.enable = true;
      x11.enable = true;
      package = pkgs.apple-cursor;
      name = "macOS";
      size = 32;
    };

    services.polybar = {
      enable = true;
      package = pkgs.polybar.override {
        i3Support = true;
        pulseSupport = true;
      };

      script = ''
        polybar main &
      '';

      settings = {
        colors = {
          bg = "#E6000000";
          bg-alt = "#E60d0909";
          sel-bg = "#3b1c1c";
          fg = "#9E7878";
          fg-bright = "#c4a3a3";
          border = "#2e2020";

          red = "#9e3c3c";
          br-red = "#bd5555";
          green = "#6f8769";
          yellow = "#9c8265";
          blue = "#5a6f82";
          cyan = "#5a8280";
          muted = "#5e4747";
        };

        "bar/main" = {
          width = "100%";
          height = "20pt";
          bottom = true;

          background = "\${colors.bg}";
          foreground = "\${colors.fg}";

          border-top-size = "1pt";
          border-color = "\${colors.border}";

          padding-left = 1;
          padding-right = 1;

          module-margin = "4pt";

          separator = "|";
          separator-foreground = "\${colors.border}";

          font-0 = "IosevkaTerm Nerd Font Mono:size=15;2";

          modules-left = "i3";
          modules-right = "cpu memory filesystem xkb pulseaudio date tray";

        };

        "module/xkb" = {
          type = "custom/script";
          exec = "(${pkgs.xkb-switch}/bin/xkb-switch -p; ${pkgs.xkb-switch}/bin/xkb-switch -W) | ${pkgs.gawk}/bin/awk '{ print toupper($0); fflush(); }'";
          tail = true;

          # Переводим вывод в верхний регистр через sed (или tr) прямо в формате или команде:
          exec-if = "command -v xkb-switch";
          format = "<label>";
          format-prefix = "KEY ";
          format-prefix-foreground = "\${colors.green}";

          label = "%output%";
          label-foreground = "\${colors.fg-bright}";

          # Переключение раскладки по клику левой кнопкой мыши
          click-left = "${pkgs.xkb-switch}/bin/xkb-switch -n";
        };

        "module/i3" = {
          type = "internal/i3";
          format = "<label-state> <label-mode>";

          label-focused = "%name%";
          label-focused-foreground = "\${colors.fg-bright}";
          label-focused-padding = 1;

          label-unfocused = "%name%";
          label-unfocused-foreground = "\${colors.muted}";
          label-unfocused-padding = 1;

          label-visible = "%name%";
          label-visible-foreground = "\${colors.fg}";
          label-visible-padding = 1;

          label-urgent = "%name%";
          label-urgent-foreground = "\${colors.br-red}";
          label-urgent-padding = 1;

          label-mode = "%mode%";
          label-mode-padding = 1;
          label-mode-background = "\${colors.red}";
          label-mode-foreground = "\${colors.fg-bright}";
        };

        # cpu_usage
        "module/cpu" = {
          type = "internal/cpu";
          interval = 5;
          format-prefix = "CPU ";
          format-prefix-foreground = "\${colors.cyan}";
          label = "%percentage%%";
        };

        "module/memory" = {
          type = "internal/memory";
          interval = 5;
          format-prefix = "RAM ";
          format-prefix-foreground = "\${colors.blue}";
          label = "%gb_used%/%gb_total%";
        };

        "module/filesystem" = {
          type = "internal/fs";
          interval = 25;
          mount-0 = "/";
          label-mounted = "%{F#6f8769}DISK%{F-} %free%";
        };

        "module/pulseaudio" = {
          type = "internal/pulseaudio";
          format-volume = "<label-volume>";
          format-volume-prefix = "VOL ";
          format-volume-prefix-foreground = "\${colors.yellow}";
          label-volume = "%percentage%%";

          label-muted = "VOL muted (%percentage%%)";
          label-muted-foreground = "\${colors.muted}";
        };

        "module/date" = {
          type = "internal/date";
          interval = 5;
          date = "%Y-%m-%d";
          time = "%H:%M";
          label = "%date% %time%";
          label-foreground = "\${colors.fg-bright}";
        };

        "module/tray" = {
          type = "internal/tray";

          format = "<tray>";
          format-background = "\${colors.bg}";
          tray-size = "70%";
          tray-spacing = "8pt";
        };
      };
    };
  };
}
