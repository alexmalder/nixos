{ config, pkgs, ... }:

{
  
  boot.kernel.sysctl = {
    "fs.file-max" = 2097152;
    "fs.nr_open" = 2097152;
    "fs.inotify.max_user_watches" = 524288;
    "fs.inotify.max_user_instances" = 8192;
  };
  
  systemd.settings.Manager = {
    DefaultLimitNOFILE = "65536:524288";
  };
  
  systemd.user.extraConfig = ''
    DefaultLimitNOFILE=65536:524288
  '';

  security.pam.loginLimits = [
    { domain = "*"; type = "soft"; item = "nofile"; value = "65536"; }
    { domain = "*"; type = "hard"; item = "nofile"; value = "524288"; }
    { domain = "@audio"; type = "-"; item = "rtprio"; value = "95"; }
    { domain = "@audio"; type = "-"; item = "memlock"; value = "unlimited"; }
  ];
}
