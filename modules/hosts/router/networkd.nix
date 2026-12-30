{
  flake.modules.nixos.router-profile =
  {
    config,
    ...
  }:
  {
    systemd.network = {
      enable = true;
      wait-online.anyInterface = true;
      networks = {
        "10-wan" = {
          matchConfig.Name = "${config.router.wanInterface}";
          networkConfig = {
            DHCP = "ipv4";
            DNSoverTLS = true;
            DNSSEC = true;
            IPForward = true;
          };
          linkConfig.RequiredForOnline = "routable";
        };
      };
    };
  };
}
