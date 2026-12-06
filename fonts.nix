{ pkgs, apple-fonts, ... }:

{
  fonts.packages = (with pkgs; [
    nerd-fonts.iosevka-term
    noto-fonts
  ]) ++ (with apple-fonts.packages.${pkgs.system}; [
    sf-pro-nerd
    sf-compact
    sf-mono-nerd
    ny
  ]);
}
