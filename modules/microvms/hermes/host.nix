{
  self,
  ...
}:
{
  flake.modules.nixos.hermes-vm-host =
  {
    config,
    ...
  }:
  {
    sops.secrets."hermes-host-ssh-key" = {
      sopsFile = "${self}/secrets/hermes.yaml";
    };

    services.caddy.virtualHosts."hermes.${config.constants.domain}".extraConfig =       ''
      reverse_proxy 10.25.0.33:9120
    '';

    systemd.tmpfiles.rules = [
      "d /run/hermes-identity 0700 root root -"
    ];

    systemd.services.hermes-host-ssh-key = {
      wantedBy = [ "multi-user.target" ];
      after = [ "sops-install-secrets.service" ];
      requires = [ "sops-install-secrets.service" ];

      serviceConfig.Type = "oneshot";

      script = ''
        install -d -m 0700 /run/hermes-identity
        install -m 0400 \
          /run/secrets/hermes-host-ssh-key \
          /run/hermes-identity/hermes-host-ssh-key
      '';
    };
  };
}
