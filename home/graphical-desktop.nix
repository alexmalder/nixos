{ config, pkgs, ... }:

{
  # Recommended so GTK/Firefox apps persist settings like dialog sizes
  programs.dconf.enable = true;
  
  # Recommended for i3blocks to find scripts in /libexec
  environment.pathsToLink = [ "/libexec" ];

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us,ru";
    variant = "";
    options = "ctrl:nocaps";
  };

  # Enable X11 and i3
  services.xserver = {
    enable = true;
    dpi = 144;
    desktopManager.xterm.enable = false;
    displayManager = {
      #defaultSession = "none+i3";
      lightdm = {
        enable = true;
        background = "/etc/nixos/pics/purple-1.jpg";
        greeters.gtk = {
          enable = true;
          extraConfig = ''
            theme-name = Orchis-Red-Dark
            icon-theme-name = Fluent dark
          '';
        };
      };
    };
    windowManager.i3 = {
      enable = true;
      extraPackages = with pkgs; [
        dmenu
        lxappearance
        feh
        rofi
        i3lock
        i3blocks
        dunst
        libnotify
        gthumb
        flat-remix-gtk
        orchis-theme
      ];
    };
  };

  ## thunar config start
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-volman
    ];
  };

  programs.xfconf.enable = true;

  services.gvfs.enable = true;
  services.udisks2.enable = true;
  ## thunar config end

  fonts.fontconfig = {
    enable = true;
    antialias = true;
    hinting = {
      enable = true;
      style = "slight"; # or "medium", "full"
    };
    subpixel = {
      rgba = "rgb"; # match your panel ("rgb", "bgr", "vrgb", "vbgr", or "none")
      lcdfilter = "default";
    };
    defaultFonts = {
      sansSerif = [ "IosevkaTerm NFM" ];
      monospace = [ "IosevkaTerm NFM" ];
      serif = [ "IosevkaTerm NFM" ];
      #sansSerif = [ "Noto Sans" ];
      #serif = [ "Noto Serif" ];
      #monospace = [ "Noto Sans Mono" ];
      #emoji = [ "Noto Color Emoji" ];
    };
  };

  environment.variables = {
    # Scales GTK 3/4 UI elements (use integer 1 or 2; 1 works well if Xft.dpi is 120-144)
    GDK_SCALE = "1"; 
    # Counter-scales GTK fonts so they don't double-scale with Xft.dpi
    GDK_DPI_SCALE = "1.0"; 
    # Scales Qt5 and Qt6 apps automatically based on Xft.dpi
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
    QT_ENABLE_HIGHDPI_SCALING = "1";
    QT_SCALE_FACTOR = "1.5";
    # Increases mouse cursor size (default is 24)
    #XCURSOR_SIZE = "48"; 
  };
}
