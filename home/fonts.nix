{ pkgs, apple-fonts, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.iosevka-term
    noto-fonts
    roboto
    roboto-mono
  ];
}
