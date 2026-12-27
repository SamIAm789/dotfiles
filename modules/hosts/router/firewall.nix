
{
  config,
  lib,
  ...
}:

let
  cfg = config.router;

  bogons4 = [
    "0.0.0.0/8"
    "10.0.0.0/8"
    "100.64.0.0/10"
    "127.0.0.0/8"
    "169.254.0.0/16"
    "172.16.0.0/12"
    "192.0.0.0/24"
    "192.0.2.0/24"
    "192.168.0.0/16"
    "198.18.0.0/15"
    "198.51.100.0/24"
    "203.0.113.0/24"
  ];

  mkNftSet = ranges:
    "{ ${lib.concatStringsSep ", " ranges} }";

in
{
  networking.nftables.enable = true;

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 0;
  };

  networking.nat = {
    enable = true;
    externalInterface = cfg.wanIF;
    internalInterfaces = [ cfg.lanIF ];
  };

  networking.firewall = {
    enable = true;
    allowPing = false;
    checkReversePath = "loose";
    filterForward = true;

    trustedInterfaces = [ cfg.lanIF ];

    extraForwardRules = ''
      iifname "${cfg.lanIF}" oifname "${cfg.wanIF}" accept
    '';
  };
}
