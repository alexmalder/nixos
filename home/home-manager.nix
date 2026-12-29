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
            bg-alt = "#E60d0c0b";
            sel-bg = "#302321";
            fg = "#77736b";
            fg-bright = "#a6a69c";
            border = "#292725";

            red = "#9c625d";
            br-red = "#b87970";
            green = "#74816b";
            yellow = "#a08e70";
            blue = "#617987";
            cyan = "#778f89";
            muted = "#595650";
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
          modules-right = "cpu memory filesystem inet xkb pulseaudio date tray";

        };

        "module/xkb" = {
          type = "custom/script";

          exec = "(${pkgs.xkb-switch}/bin/xkb-switch -p; ${pkgs.xkb-switch}/bin/xkb-switch -W) | ${pkgs.gawk}/bin/awk '{ print toupper($0); fflush(); }'";
          tail = true;

          format = "󰌌 <label>";

          format-foreground = "\${colors.icon}";

          label = "%output%";
          label-foreground = "\${colors.fg}";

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

        "module/cpu" = {
          type = "internal/cpu";
          interval = 5;

          format-prefix = "󰻠 ";
          format-prefix-foreground = "\${colors.icon}";

          label = "%percentage%%";
        };

        "module/memory" = {
          type = "internal/memory";
          interval = 5;

          format-prefix = "󰍛 ";
          format-prefix-foreground = "\${colors.icon}";

          label = "%gb_used%/%gb_total%";
        };

        "module/filesystem" = {
          type = "internal/fs";
          interval = 25;
          mount-0 = "/";

          label-mounted = "󰋊 %free%";
          label-mounted-foreground = "\${colors.fg}";
        };

        "module/inet" = {
          type = "internal/network";
          interface = "wlp0s20f0u4";
          interval = 2;

          format-connected = "<ramp-signal> <label-connected>";
          format-connected-foreground = "\${colors.icon}";

          label-connected = "↓ %downspeed% ↑ %upspeed%";
          label-connected-foreground = "\${colors.fg}";

          format-disconnected = "󰖪";
          format-disconnected-foreground = "\${colors.muted}";

          ramp-signal-0 = "󰤟";
          ramp-signal-1 = "󰤢";
          ramp-signal-2 = "󰤥";
          ramp-signal-3 = "󰤨";
        };

        "module/pulseaudio" = {
          type = "internal/pulseaudio";

          format-volume = "󰕾 <label-volume>";
          format-volume-foreground = "\${colors.icon}";

          label-volume = "%percentage%%";
          label-volume-foreground = "\${colors.fg}";

          label-muted = "󰖁 muted";
          label-muted-foreground = "\${colors.muted}";
        };

        "module/date" = {
          type = "internal/date";
          interval = 5;
          date = "%Y-%m-%d";
          time = "%H:%M";

          label = "%date% %time%";
          label-foreground = "\${colors.fg}";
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
