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
      ./ui.nix
      ./home-manager.nix
      ./fonts.nix
      #./gitlab-runner.nix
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
  nixpkgs.config.allowUnfree = true;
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
    lsof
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
    gnumake
    pulseaudio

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

  systemd.services.buildkitd = {
    description = "BuildKit daemon";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" "containerd.service" ];
    requires = [ "containerd.service" ];
    path = with pkgs; [ runc crun git cni-plugins ];
    serviceConfig = {
      ExecStart = "${pkgs.buildkit}/bin/buildkitd --oci-worker=false --containerd-worker=true --containerd-worker-namespace=default";
      Restart = "always";
    };
  };
}
