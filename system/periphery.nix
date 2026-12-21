{ config, pkgs, ... }:

{
  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Bluetooth setup
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true; # Automatically turns on Bluetooth on startup
  };

  services.blueman.enable = true;
}
