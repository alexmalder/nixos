{
  config,
  pkgs,
  lib,
  ...
}:

{
  # 1. Enable the host OpenSSH server
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # 2. Configure Gitea
  services.gitea = {
    enable = true;
    user = "git";
    group = "git";

    # Persistent Gitea state/work directory
    stateDir = "/var/lib/gitea";

    # Lightweight single-server database; PostgreSQL is also a good choice
    # for larger or busier instances.
    database.type = "sqlite3";

    # Service settings
    settings = {
      service.DISABLE_REGISTRATION = false;
      server = {
        ROOT_URL = "https://git.homeserver.local/";
        HTTP_ADDR = "127.0.0.1";
        HTTP_PORT = 3000;
        # Tell Gitea to rely on the system's OpenSSH server
        START_SSH_SERVER = false;
        SSH_PORT = lib.head config.services.openssh.ports; # Usually 22
      };
    };
  };

  # 3. Ensure the git user and group exist with a valid shell for SSH
  users.users.git = {
    isSystemUser = true;
    group = "git";
    home = "/var/lib/gitea";
    shell = "${pkgs.bash}/bin/bash"; # Required for OpenSSH to execute git-shell commands
  };
  users.groups.git = { };
}
