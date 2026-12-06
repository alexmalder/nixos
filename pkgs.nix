{ config, pkgs, ... }:

{
  # Install firefox
  programs.firefox.enable = true;

  # Install email client
  programs.evolution.enable = true;

  # Enable Zsh system-wide (required so NixOS registers it in /etc/shells)
  programs.zsh.enable = true;

  # Setup gpg agent
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # Use for obsidian (and apple fonts)
  nixpkgs.config.allowUnfree = true;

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

    # --- Terminal & Shell Enhancements ---
    vim
    neovim
    eza
    fzf
    ripgrep
    nnn
    tmux
    zoxide

    # --- System Monitoring & Containers ---
    htop
    btop
    ctop
    k9s

    # --- Networking & Security ---
    dig
    nmap
    net-tools
    sshpass
    pass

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
    qutebrowser
    obsidian
    picom
    libreoffice
    telegram-desktop
    vscode
  ];
}
