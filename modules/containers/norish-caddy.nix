{
  flake.modules.nixos.norish-hm = {
    services.caddy.virtualHosts."*.${domain}".extraConfig = ''
      @norish host norish.${domain}
reverse_proxy @norish 127.0.0.1:7000
      '';
    };
  };
}