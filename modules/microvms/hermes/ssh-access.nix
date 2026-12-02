{
  flake.modules.nixos.hermes-ssh-access =
  {
    pkgs,
    ...
  }:
  {
    users.users.hermes = {
      isSystemUser = true;
      group = "hermes";
      home = "/var/lib/hermes";
      createHome = true;
      shell = pkgs.bashInteractive;
      extraGroups = [ "systemd-journal" ];

      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ7snzAzQk3WYIsVZ+y0OhMd2EV9XjRcGUql7fObE0V7 hermes@nixos-server"
      ];
    };

    users.groups.hermes = {};

    services.openssh.extraConfig = ''
      Match User hermes
        PasswordAuthentication no
        AllowTcpForwarding no
        X11Forwarding no
        PermitTTY no
    '';
  };
}
