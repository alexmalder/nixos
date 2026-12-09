# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ 
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./user-account.nix
      ./pkgs.nix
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
      ./periphery.nix
      ./limits.nix
      #./gitlab-runner.nix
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

  security.pki.certificateFiles = [ ./certs/homeserver.crt ];

  services.prometheus.exporters.node = {
    enable = true;
    port = 9000;
  };
}
