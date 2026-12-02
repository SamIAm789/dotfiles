{
  self,
  ...
}:
{
  flake.modules.nixos.hermes-ssh =
  {
    config,
    ...
  }:
  {

    sops.secrets."ssh-key" = {
      sopsFile = "${self}/secrets/hermes.yaml";
    };

    systemd.services.hermes-ssh-client-key = {
      wantedBy = [ "multi-user.target" ];
      after = [ "sops-install-secrets.service" ];
      requires = [ "sops-install-secrets.service" ];

      serviceConfig = {
        Type = "oneshot";
        User = "root";
      };

      script = ''
        install -d -m 0700 -o hermes -g hermes /var/lib/hermes/.ssh
        install -m 0600 -o hermes -g hermes \
          ${config.sops.secrets."ssh-key".path} \
          /var/lib/hermes/.ssh/id_ed25519
      '';
    };
  };
}
