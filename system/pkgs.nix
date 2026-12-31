{ config, pkgs, ... }:

{
  # Install email client
  programs.evolution.enable = true;

  # Enable Zsh system-wide (required so NixOS registers it in /etc/shells)
  programs.zsh.enable = true;

  # Setup gpg agent
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # Duplicate
  #services.gnome.gcr-ssh-agent.enable = false;
  #programs.ssh.startAgent = true;

  # Use for obsidian (and apple fonts)
  nixpkgs.config.allowUnfree = true;

  services.happ-cli = {
    enable = true;
    mode = "proxy";
  };

  # Install packages
  environment.systemPackages = with pkgs; [
    # --- Core CLI & File Utilities ---
    git
    wget
    tree
    jq
    yq
    lsof
    ncdu
    cliamp
    glow
    nb
    unzip

    # --- Terminal & Shell Enhancements ---
    vim
    neovim
    eza
    fzf
    ripgrep
    nnn
    tmux
    zoxide
    nix-search-cli
    nix-output-monitor
    nil
    nixfmt
    yamlfmt
    xdotool
    xclip
    xkb-switch
    smartmontools
    openssl
    imwheel
    inotify-tools
    terraform

    # --- System Monitoring & Containers ---
    htop
    btop
    ctop
    k9s
    cri-tools

    # --- Networking & Security ---
    dig
    nmap
    net-tools
    tcpdump
    sshpass
    pass
    passage
    age

    # --- Development: Languages & Build Tools ---
    go
    gopls
    gotools
    nodejs_26
    virtualenv
    gcc
    gnumake

    # --- Development: Language Servers, Linters & Formatters ---
    pyright
    yaml-language-server
    bash-language-server
    markdownlint-cli
    markdownlint-cli2
    tree-sitter
    prettier

    # --- Audio & Multimedia ---
    pulseaudio
    alsa-utils
    qjackctl

    # --- GUI & Desktop Applications ---
    kitty
    mpv
    obsidian
    picom
    libreoffice
    telegram-desktop
    google-chrome
  ];
}
