{ config, pkgs, ... }:
{
  # Define a user account. Don't forget to set a password with passwd.
  users.users."alexmalder" = {
    isNormalUser = true;
    description = "alexmalder";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
  };

  # General user account not require password
  security.sudo.extraRules = [
    {
      users = [ "alexmalder" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
