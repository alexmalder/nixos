# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ 
      # Include the results of the hardware scan.
      ./hardware-configuration.nix

      ./system/limits.nix
      ./system/networking.nix
      ./system/periphery.nix
      ./system/pkgs.nix
      #./system/proxy.nix
      ./system/user-account.nix
      ./system/video.nix

      ./home/fonts.nix
      ./home/graphical-desktop.nix
      ./home/home-manager.nix
      
      ./services/bind.nix
      ./services/gitea.nix
      ./services/haproxy.nix
      ./services/kubernetes-single-node.nix
      ./services/loki.nix
      ./services/vector.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Set your time zone.
  time.timeZone = "Europe/Moscow";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05";

  # Some features
  nix.settings.experimental-features = [ 
    "nix-command" 
    "flakes" 
  ];

  # nix.settings = {
  #   cores = 1;
  #   max-jobs = 1;
  # };

  environment.sessionVariables = {
    GOPATH = "$HOME/.go";
    PATH = [
      "$HOME/.go/bin"
      "$HOME/.cargo/bin"
      "$HOME/.local/bin"
    ];
  };

  security.pki.certificateFiles = [ 
    # old local certificate
    ./certs/homeserver.crt
    # new local root
    ./certs/ca.crt
  ];

  services.prometheus.exporters.node = {
    enable = true;
    port = 9000;
  };

}
