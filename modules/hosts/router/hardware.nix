{
  flake.modules.nixos.router-hardware = {

    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
      options = [ "mode=0755" ];
    };
  };
}
