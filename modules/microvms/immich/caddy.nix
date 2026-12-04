{
  flake.modules.nixos.immich-host =
  {
    config,
    ...
  }:
  {

    services.caddy.virtualHosts."immich.${config.constants.domain}".extraConfig =       ''
      reverse_proxy 100.100.0.7:2284
    '';
  };
}