{
  inputs,
  ...
}:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "delltab";

  flake.modules.nixos.delltab =
  {
    pkgs,
    ...
  }:
  {
    imports = with inputs.self.modules.nixos; [
      delltab-hardware
      general-desktop
      base
      hardware
      gnome
      nebula-dns
      sam
    ];

   # home-manager.sharedModules = with inputs.self.modules.homeManager; [
   #   wluma-framework
   # ];

    system.stateVersion = "26.05";
  };
}
