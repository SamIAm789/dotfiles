{
  flake.modules.nixos.norish-hm =
  {
    config,
    ...
  }:
  {
    services.caddy.virtualHosts."norish.${config.constants.domain}".extraConfig = ''
      reverse_proxy @norish 127.0.0.1:7000
    '';
  };
}
