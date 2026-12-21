{
  flake.modules.nixos.unbound = {
    services.unbound.settings.server = {
     local-zone = [
       ''"pertaka.duckdns.org" redirect''
      ];

      local-data = [
        ''"pertaka.duckdns.org. A 10.25.0.24"''
      ];
    };
  };
}