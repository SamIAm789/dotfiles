{
  flake.modules.nixos.tpm = {
    security.tpm2 = {
      enable = true;
      tctiEnvironment.enable = true;
    };

    users.users.sam.extraGroups = [ "tss" ];
  };
}
