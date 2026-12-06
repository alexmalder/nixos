{ config, pkgs, ... }:

{
  # Install firefox.
  programs.firefox.enable = true;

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
}
