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

        # Injects entries into /etc/hosts inside job containers
        dockerExtraHosts = [
          "git.homeserver.local:192.168.0.90"
          "kubeapi.homeserver.local:192.168.0.100"
        ];
      };
    };
  };
}

