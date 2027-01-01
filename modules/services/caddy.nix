{
  self,
  ...
}:
{
  flake.modules.nixos.caddy =
  {
    config,
    lib,
    pkgs,
    ...
  }:
  {
    services.caddy = {
      enable = true;

      package = pkgs.caddy.withPlugins {
        plugins = [
        "github.com/caddy-dns/duckdns@v0.5.0"
        ];
        hash = "sha256-nRCfz4tNTP6wQZShcFzZX7y3r8T71gq8WEQZ4MViY7U=";
      };

      openFirewall = true;

      virtualHosts."*.${config.constants.domain}".extraConfig = ''
        tls {
          dns duckdns {env.DUCKDNS_API_TOKEN}
        }

        @ha host ha.${config.constants.domain}
        reverse_proxy @ha 10.25.0.31:8123

        @twcmanager host twcmanager.${config.constants.domain}
        reverse_proxy @twcmanager 10.25.0.221:8080
      '';
    };

    sops.secrets."duckdns-token" = {
      sopsFile = "${self}/secrets/secrets.yaml";
      key = "duckdns-token";
      format = "yaml";
    };

    sops.templates."caddy.env" = {
      content = ''
        DUCKDNS_API_TOKEN=${config.sops.placeholder."duckdns-token"}
      '';
      restartUnits = [ "caddy.service" ];
    };

    services.caddy.environmentFile =
    config.sops.templates."caddy.env".path;
  };
}
