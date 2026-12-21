{ config, pkgs, ... }:

let
  proxyAddr = "socks5://127.0.0.1:10808";
  noProxyList = builtins.concatStringsSep "," [
    ".homeserver.local"
    "homeserver.local"
    "192.168.0.90"
    "192.168.0.100"
    "127.0.0.1"
    "localhost"
    ".ru"
    ".google.com"
    "google.com"
    ".qwen.ai"
    "qwen.ai"
  ];
in
{
  networking.proxy = {
    default = proxyAddr;
    noProxy = noProxyList;
  };
}
