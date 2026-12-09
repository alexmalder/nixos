{ config, pkgs, ... }:

let
  # For single-node setups with easyCerts
  # This address setup manually
  kubeMasterIP = "192.168.0.90";
  kubeMasterHostname = "kubeapi.homeserver.local";
  kubeMasterAPIServerPort = 6443;
in {
  # 1. Resolve the master hostname locally
  networking.extraHosts = "${kubeMasterIP} ${kubeMasterHostname}";

  # 2. Install essential administration tools
  environment.systemPackages = with pkgs; [
    kubectl
    kubernetes
    kubernetes-helm
    argocd
    nerdctl
  ];

  # 2.1. Setup cert manager
  services.certmgr = {
    renewInterval = "72h"; # default is 30m, why?
  };

  # 3. Enable vanilla Kubernetes services
  services.kubernetes = {
    roles = [ "master" "node" ]; # Combines control plane and worker
    masterAddress = kubeMasterHostname;
    apiserverAddress = "https://${kubeMasterHostname}:${toString kubeMasterAPIServerPort}";
    easyCerts = true;

    apiserver = {
      securePort = kubeMasterAPIServerPort;
      advertiseAddress = kubeMasterIP;
      # for test openebs
      allowPrivileged = true;
    };

    addons.dns = {
      enable = true;
      corednsImage = pkgs.dockerTools.pullImage {
        #imageName = "coredns/coredns";
        #imageDigest = "sha256:0a9d8c8ddf34347eb59aad9a8784f0710de88d6d112726d11d271f9bc6daca26";
        #hash = "sha256-VgorHUi+sJG1zMN+pLjedYbG3owsv3J7IZSM4ggr1X8=";

        imageName = "git.homeserver.local/devopsfaith/coredns";
        imageDigest = "sha256:3429e3bbffb1e839470c4a3541d4d78aca84a1394c75a539d0200c58c63196ac";
        hash = "sha256-3OPj3i3TzYQM7MOO+8+oBt83nsZi2LIs7gXojk8V1KQ=";

        finalImageTag = "1.15.0";
      };
    };

    # Highly recommended: Disable swap check if your NixOS machine uses swap
    kubelet.extraOpts = "--fail-swap-on=false";
  };

  #systemd.services.etcd.serviceConfig = {
  #  Nice = -15;
  #  IOSchedulingClass = "realtime";
  #  IOSchedulingPriority = 0;
  #};

  # Local pvc (openebs)
  systemd.tmpfiles.rules = [
    "d /var/openebs/local 0755 root root -"
  ];

  # Build docker images with containerd (nerdctl)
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
