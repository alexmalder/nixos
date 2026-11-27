# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ 
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./networking.nix
      ./video.nix
      ./loki.nix
      ./gitea.nix
      ./haproxy.nix
      ./kubernetes-single-node.nix
      ./vector.nix
      ./gitlab-runner.nix
      ./ui.nix
      ./home-manager.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Set your time zone.
  time.timeZone = "Europe/Moscow";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Recommended for i3blocks to find scripts in /libexec
  environment.pathsToLink = [ "/libexec" ];

  # Recommended so GTK/Firefox apps persist settings like dialog sizes
  programs.dconf.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us,ru";
    variant = "";
    options = "grp:win_space_toggle";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."alexmalder" = {
    isNormalUser = true;
    description = "alexmalder";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "docker" ];
  };



  # Install firefox.
  programs.firefox.enable = true;

  programs.evolution.enable = true;

  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    git
    vim
    neovim
    eza
    fzf
    ripgrep
    wget
    nnn
    dig
    tmux
    zoxide 
    htop
    btop
    tree
    jq
    yq
    pass
    nmap
    ncdu
    sshpass
    ctop
    k9s
    net-tools
    cliamp
    glow
    go
    gopls 
    gotools
    virtualenv
    pyright
    nodejs_26
    yaml-language-server
    bash-language-server
    markdownlint-cli
    markdownlint-cli2
    tree-sitter
    prettier
    gcc
    gnumake # Optional: include build tools as needed

    # gui apps
    kitty
    qutebrowser
    floorp-bin
    obsidian
    nb
    qjackctl
    picom
    alsa-utils
    libreoffice
    telegram-desktop
    vscode
  ];

  fonts.packages = with pkgs; [ 
    nerd-fonts.iosevka-term
    nerd-fonts.ubuntu-mono
    noto-fonts
    noto-fonts-color-emoji
    googlesans-code
  ];

  # Enable Zsh system-wide (required so NixOS registers it in /etc/shells)
  programs.zsh.enable = true;

  # Setup gpg agent
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

  # Bluetooth setup
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true; # Automatically turns on Bluetooth on startup
  };

  # Some features
  nix.settings.experimental-features = [ 
    "nix-command" 
    "flakes" 
  ];

  services.transmission = {
    enable = true;
    package = pkgs.transmission_4;
    user = "alexmalder"; # Defaults to "transmission"
    group = "users";        # Defaults to "transmission"
    downloadDirPermissions = "640"; # Optional: allows group read/write/execute
    settings = {
      download-dir = "/var/lib/transmission/Downloads";
      rpc-bind-address = "127.0.0.1"; # use "0.0.0.0" for remote access
      rpc-whitelist-enabled = true;
    };
  };

  security.pki.certificateFiles = [ ./certs/homeserver.crt ];

  security.sudo.extraRules = [
    {
      users = [ "alexmalder" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # virtualisation.docker.enable = true;

  # services.prometheus.exporters.node = {
  #   enable = true;
  #   port = 9000;
  # };

  # services.prometheus.exporters.systemd = {
  #   enable = true;
  #   port = 9558;
  # };

  # fileSystems."/var/lib/containerd" = {
  #   device = "/dev/disk/by-uuid/74e88012-0632-4c5d-96b1-42c597c39e60";
  #   fsType = "ext4";
  #   options = [ "defaults" "nofail" ];
  # };

  # boot.kernelParams = [ "systemd.swap=0" ];
}
