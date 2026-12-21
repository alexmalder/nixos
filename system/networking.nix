{ config, pkgs, ... }:

{
  # Enable and setup networking
  networking = {
    nameservers = [ "192.168.0.90" ];
    networkmanager = {
      enable = true;
      dns = "none";
    };
  };

  # Setup hostname
  networking.hostName = "devopsfaith-desktop"; # Define your hostname.

  # Enables wireless support via wpa_supplicant.
  # networking.wireless.enable = true;

  networking.firewall.trustedInterfaces = [
    "cilium_host"
    "cilium_net"
    "cilium_vxlan"
    "lxc+"
  ];

  # Open ports in the firewall.
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      # ssh
      22
      # bind
      53
      # haproxy
      80
      443
      # kubernetes
      6443 
      10250
      # loki
      3100
      # node exporter
      9000
      # systemd exporter
      9558
    ];
  };

  networking.firewall.allowedUDPPorts = [ 
    53 
  ];
  
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
}
