{
  flake.modules.nixos.router = {

    services.dnsmasq.settings.dhcp-host = [
    # MAC, IP, hostname, lease time

    "3c:52:a1:f6:66:f2, 10.25.0.2, tplinkswitch, infinite"
    "34:85:84:27:ac:c0, 10.25.0.3, ap650-1, infinite"
    "34:85:84:27:be:40, 10.25.0.4, ap650-2, infinite"
    "34:85:84:27:ed:00, 10.25.0.5, ap650-3, infinite"
    "34:85:84:27:ed:00, 10.25.0.6, ap-650-4, infinite"
    "02:b3:ea:cd:33:43, 10.25.0.24, server, infinite"
    "01:dc:a6:32:44:d4:3f, 10.25.0.30, twcmanager, infinite"
    "02:59:f1:9d:db:8c, 10.25.0.31, haos, infinite"
    "00:1d:c0:78:f7:47, 10.25.0.32, enphase, infinite"
    "02:8c:fd:e6:ef:df, 10.25.0.33, Hermes, infinite"
    "02:31:63:03:c1:ae, 10.25.0.34, immich, infinite"
    "10:5a:17:3d:5a:6c, 10.25.0.40, pool-heater, infinite"
    "ec:b5:fa:2e:dc:b2, 10.25.0.41, hue-hub, infinite"
    
      "aa:bb:cc:dd:ee:ff,10.25.0.10,server,infinite"
    "11:22:33:44:55:66,10.25.0.11,nas,24h"
    "de:ad:be:ef:00:01,10.25.0.20,printer"
  ];
  };
}