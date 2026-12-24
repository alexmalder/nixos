## nixos kubernetes components

1. etcd
2. flannel -> cilium

   ```nix
   # try fix bin dir (bug)
   {
     virtualisation.containerd.settings = {
       plugins."io.containerd.cri.v1.runtime".cni = {
         bin_dirs = [
           "/opt/cni/bin"
           "/opt/cilium-cni/bin"
         ];
       };
     };
   }
   ```

   ```yaml
   # cilium
   cni:
     binPath: /opt/cilium-cni/bin
   ```

   ```bash
   helm get manifest cilium -n kube-system
   ```

3. kube-apiserver
4. kube-certmgr-bootstrap
5. kube-controller-mananger
6. kube-proxy
7. kube-scheduler
8. kubelet

### structure

1. gitea (container registry, chartmuseum)
2. loki (kubernetes logs scraped with promtail from kubernetes)
3. vector (remote write)

## todo

- [ ] blackbox with vector
- [ ] remove easy certs

## agenix - how to use

### build agenix

```nix
nix build github:ryantm/agenix --offline -o /tmp/agenix-bin
```

### encrypt

```nix
agenix -- -e homeserver.pem.age
```

### use in code

```nix
age.secrets."homeserver.pem" = {
    file = ./secrets/homeserver.pem.age;
    owner = "haproxy";
    group = "haproxy";
    mode = "0400";
};
```

### extract path

```nix
bind 192.168.0.90:443 ssl crt ${config.age.secrets."homeserver.pem".path}
```

## may be userful

### enable docker

```nix
# Enable Docker and configure registry mirrors.
virtualisation.docker = {
  enable = true;
  daemon.settings = {
    registry-mirrors = [
      "https://cr.yandex/mirror"
      "https://mirror.gcr.io"
    ];
  };
};
```

### mount disk for containerd

```nix
fileSystems."/var/lib/containerd" = {
  device = "/dev/disk/by-uuid/74e88012-0632-4c5d-96b1-42c597c39e60";
  fsType = "ext4";
  options = [ "defaults" "nofail" ];
};
```

### disable swap

```nix
boot.kernelParams = [ "systemd.swap=0" ];
```

### install transmission daemon

```nix
services.transmission = {
  enable = true;
  package = pkgs.transmission_4;
  user = "alexmalder";              # Defaults to "transmission"
  group = "users";                  # Defaults to "transmission"
  downloadDirPermissions = "640";   # Optional: allows group read/write/execute
  settings = {
    download-dir = "/var/lib/transmission/Downloads";
    rpc-bind-address = "127.0.0.1"; # use "0.0.0.0" for remote access
    rpc-whitelist-enabled = true;
  };
};
```

## nerdctl

Delete all unused images

```nix
sudo nerdctl image prune --all --namespace k8s.io
```
