{
  config,
  lib,
  pkgs,
  ...
}:

let
  # For single-node setups with easyCerts
  # This address setup manually
  kubeMasterIP = "192.168.0.90";
  kubeMasterHostname = "kubeapi.homeserver.local";
  kubeMasterAPIServerPort = 6443;
in
{
  # 1. Resolve the master hostname locally
  networking.extraHosts = "${kubeMasterIP} ${kubeMasterHostname}";

  # 2. Install essential administration tools
  environment.systemPackages = with pkgs; [
    kubectl
    kubernetes
    kubernetes-helm
    cilium-cli
    hubble
    argocd
    nerdctl
  ];

  # 2.1. Setup cert manager (by default easyCerts make 30-days expiration time)
  services.certmgr = {
    # Check every hour if certs need renewal
    renewInterval = "24h";
    # Start renewal attempts before expiry
    validMin = "336h";
    # Prometheus metrics endpoint (optional)
    metricsPort = 9488;
    metricsAddress = "127.0.0.1";
  };

  # 3. Enable vanilla Kubernetes services
  services.kubernetes = {
    roles = [
      "master"
      "node"
    ]; # Combines control plane and worker
    masterAddress = kubeMasterHostname;
    apiserverAddress = "https://${kubeMasterHostname}:${toString kubeMasterAPIServerPort}";
    easyCerts = true;

    apiserver = {
      securePort = kubeMasterAPIServerPort;
      advertiseAddress = kubeMasterIP;
      # openebs settings
      allowPrivileged = true;
    };

    flannel.enable = false;

    kubelet = {
      extraOpts = "--fail-swap-on=false";
      cni.packages = [ ]; # Убираем стандартные пакеты CNI, чтобы не конфликтовали с Cilium
    };

    addons.dns = {
      enable = true;
      corednsImage = pkgs.dockerTools.pullImage {
        imageName = "git.homeserver.local/devopsfaith/coredns";
        imageDigest = "sha256:3429e3bbffb1e839470c4a3541d4d78aca84a1394c75a539d0200c58c63196ac";
        hash = "sha256-3OPj3i3TzYQM7MOO+8+oBt83nsZi2LIs7gXojk8V1KQ=";
        finalImageTag = "1.15.0";
      };
      # Custom Corefile with forwarding to BIND server
      corefile = ''
        .:10053 {
          errors
          health :10054
          kubernetes ${config.services.kubernetes.addons.dns.clusterDomain} in-addr.arpa ip6.arpa {
            pods insecure
            fallthrough in-addr.arpa ip6.arpa
          }

          # The local zone is forwarded to BIND.
          forward homeserver.local 192.168.0.90

          # External traffic can be sent to BIND (if recursion is enabled) or directly to 8.8.8.8.
          forward . 192.168.0.90 {
            except homeserver.local
          }

          prometheus :10055
          cache 30
          loop
          reload
          loadbalance
        }
      '';
    };

    proxy.enable = false;

  };

  # for cillium
  boot.kernelModules = [
    "br_netfilter"
    "ip_tables"
    "iptable_nat"
  ];

  virtualisation.containerd.settings = {
    version = lib.mkForce 4;

    plugins."io.containerd.cri.v1.runtime".cni.bin_dirs = [
      "/opt/cni/bin"
      "/opt/cilium-cni/bin"
    ];
  };

  # Local pvc (openebs)
  systemd.tmpfiles.rules = [
    "d /var/openebs/local 0755 root root -"
  ];

  # Setup docker with mirrors
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      registry-mirrors = [
        "https://cr.yandex/mirror"
        "https://mirror.gcr.io"
      ];
    };
  };

  # Build docker images with containerd (nerdctl)
  #systemd.services.buildkitd = {
  #  description = "BuildKit daemon";
  #  wantedBy = [ "multi-user.target" ];
  #  after = [ "network.target" "containerd.service" ];
  #  requires = [ "containerd.service" ];
  #  path = with pkgs; [ runc crun git cni-plugins ];
  #  serviceConfig = {
  #    ExecStart = "${pkgs.buildkit}/bin/buildkitd --oci-worker=false --containerd-worker=true --containerd-worker-namespace=default";
  #    Restart = "always";
  #  };
  #};
}
