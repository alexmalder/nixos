{ config, pkgs, ... }:
let
  homeserverZone = pkgs.writeText "db.homeserver.local" ''
    $TTL 300
    @ IN SOA ns1.homeserver.local. hostmaster.homeserver.local. (
      2026061201 ; serial — increment when changing the zone
      3600       ; refresh
      900        ; retry
      1209600    ; expire
      300        ; negative cache TTL
    )

    @       IN NS ns1.homeserver.local.
    ns1     IN A  192.168.0.100

    argocd  IN A  192.168.0.100
    grafana IN A  192.168.0.100
    vminsert IN A 192.168.0.100
    vmselect IN A 192.168.0.100
    vault   IN A  192.168.0.100

    git     IN A  192.168.0.90
    loki    IN A  192.168.0.90
    kubeapi IN A  192.168.0.90
  '';
in
{
  # Enable bind
  services.bind = {
    enable = true;
    listenOn = [ "127.0.0.1" "192.168.0.90" ];
    cacheNetworks = [ 
      "127.0.0.0/8"
      "192.168.0.0/24"
      "10.0.0.0/8" # Allow cilium pods
    ];
    forwarders = [ "8.8.8.8" ];
    extraOptions = ''
      recursion yes;
      allow-recursion { 127.0.0.0/8; 192.168.0.0/24; 10.0.0.0/8; };
      dnssec-validation auto;
    '';

    zones."homeserver.local" = {
      master = true;
      file = homeserverZone;
      allowQuery = [ 
        "127.0.0.0/8"
        "192.168.0.0/24"
        "10.0.0.0/8" # Allow cilium pods
      ];
    };
  };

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

  # Configure network proxy if necessary
  #networking.proxy.default = "socks5://127.0.0.1:10808/";
  #networking.proxy.noProxy = "127.0.0.1,localhost,homeserver.local";
}
