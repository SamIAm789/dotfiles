{
  inputs,
  self,
  ...
}:
{
  flake.nixosConfigurations =
    inputs.self.lib.mkMicroVM "x86_64-linux" "hermes";

  flake.modules.nixos.hermes =
  {
    lib,
    ...
  }:
  {
    imports = [
      self.modules.nixos.hermes-agent
      self.modules.nixos.sops
    ];

    microvm = {
      hypervisor = "cloud-hypervisor";
      vcpu = 2;
      mem = 4096;
      vsock = {
        cid = 102;
        ssh.enable = true;
      };
      volumes = [
        {
          image = "/persist/microvms/hermes/root/root.img";
          mountPoint = "/";
          size = 16384;
          fsType = "ext4";
          autoCreate = true;
        }
      ];
        shares = [
          {
            source = "/persist/microvms/hermes/data";
            mountPoint = "/var/lib/hermes";
            tag = "hermes-data";
            proto = "virtiofs";
            socket= "hermes-data.sock";
          }
          {
            proto = "virtiofs";
            tag = "hermes-identity";
            source = "/run/hermes-identity";
            mountPoint = "/run/hermes-identity";
            socket = "hermes-identity.sock";
            readOnly = true;
          }
        ];
    };

    sops.age.sshKeyPaths = lib.mkForce [
      "/run/hermes-identity/hermes-host-ssh-key"
    ];

    system.stateVersion = "26.05";
  };
}
