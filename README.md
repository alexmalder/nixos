## nixos kubernetes components

1. etcd
2. flannel -> cilium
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
virtualisation.docker.enable = true;
```

### install node-exporter

```nix
services.prometheus.exporters.node = {
  enable = true;
  port = 9000;
};
```

### install systemd-exporter

```nix
services.prometheus.exporters.systemd = {
  enable = true;
  port = 9558;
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
  user = "alexmalder"; # Defaults to "transmission"
  group = "users";        # Defaults to "transmission"
  downloadDirPermissions = "640"; # Optional: allows group read/write/execute
  settings = {
    download-dir = "/var/lib/transmission/Downloads";
    rpc-bind-address = "127.0.0.1"; # use "0.0.0.0" for remote access
    rpc-whitelist-enabled = true;
  };
};
```

## gitlab-runner

### gitlab-runner-token.age

```bash
CI_SERVER_URL=https://gitlab.com/
CI_SERVER_TOKEN=<token>
```

### nix config

```nix
{ config, pkgs, ... }:

{
  age.secrets = {
    gitlab-runner-token.file = ./secrets/gitlab-runner-token.age;
    gitlab-homeserver-crt.file = ./secrets/homeserver.crt.age;
    gitlab-homeserver-key.file = ./secrets/homeserver.key.age;
  };

  # Expose the decrypted cert and key to the DynamicUser runner service
  systemd.services.gitlab-runner.serviceConfig.LoadCredential = [
    "homeserver.crt:${config.age.secrets.gitlab-homeserver-crt.path}"
    "homeserver.key:${config.age.secrets.gitlab-homeserver-key.path}"
  ];

  # Enable Docker
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      registry-mirrors = [
        "https://cr.yandex/mirror"
        "https://mirror.gcr.io"
      ];
    };
  };

  # Add gitlab-runner to the docker group (and wheel if needed)
  users.users.gitlab-runner.isSystemUser = true;
  users.groups.gitlab-runner = {};
  users.users.gitlab-runner.group = "gitlab-runner";
  users.users."gitlab-runner".extraGroups = [ "docker" "wheel" ];

  # Configure GitLab Runner with the Docker executor
  services.gitlab-runner = {
    enable = true;
    extraPackages = with pkgs; [
      sudo
      git
      bash
    ];
    settings = {
      concurrent = 1;
      check_interval = 5;
    };
    services = {
      my-nixos-runner = {
        authenticationTokenConfigFile = config.age.secrets.gitlab-runner-token.path;
        executor = "docker";
        dockerImage = "docker:29-cli";

        # Bind-mount the credential files and Docker socket into every job container
        dockerVolumes = [
          "/var/run/docker.sock:/var/run/docker.sock"
          "/run/credentials/gitlab-runner.service/homeserver.crt:/etc/gitlab-runner/certs/homeserver.crt:ro"
          "/run/credentials/gitlab-runner.service/homeserver.key:/etc/gitlab-runner/certs/homeserver.key:ro"
        ];

        # Instruct Git inside the job container to use the mounted client cert/key
        environmentVariables = {
          GIT_SSL_CERT = "/etc/gitlab-runner/certs/homeserver.crt";
          GIT_SSL_KEY = "/etc/gitlab-runner/certs/homeserver.key";
        };

        # Pass mTLS flags to gitlab-runner register so they are written to config.toml
        registrationFlags = [
          "--tls-cert-file=/run/credentials/gitlab-runner.service/homeserver.crt"
          "--tls-key-file=/run/credentials/gitlab-runner.service/homeserver.key"
        ];
      };
    };
  };
}
```

## haproxy

```nix
{ config, age, ... }:

{
  age.secrets."homeserver.pem" = {
    file = ./secrets/homeserver.pem.age;
    owner = "haproxy";
    group = "haproxy";
    mode = "0400";
  };

  services.haproxy = {

    enable = true;

    config = ''
      global
        log stdout format raw local0

      defaults
        log global
        mode http
        option httplog
        timeout connect 5s
        timeout client  60s
        timeout server  60s

      frontend http_in
        bind 192.168.0.90:80
        http-request redirect scheme https code 301

      frontend https_in
        bind 192.168.0.90:443 ssl crt ${config.age.secrets."homeserver.pem".path}
        http-request set-header Host %[req.hdr(Host)]
        http-request set-header X-Forwarded-Proto https

        acl is_git hdr(host),host_only -i git.homeserver.local
        use_backend gitea if is_git

        acl is_loki hdr(host),host_only -i loki.homeserver.local
        use_backend loki if is_loki

        default_backend loki

      backend gitea
        server app1 127.0.0.1:3000 check

      backend loki
        server app1 127.0.0.1:3100 check
    '';
  };

  systemd.services.haproxy = {
    after = [ "NetworkManager.service" "NetworkManager-wait-online.service" ];
    wants = [ "NetworkManager-wait-online.service" ];
  };
}
```

## nerdctl

Delete all unused images

```nix
sudo nerdctl image prune --all --namespace k8s.io
```
