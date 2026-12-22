{
  self,
  ...
}:
{
  flake.modules.nixos.router = {

    imports = with self.modules.nixos =
    [
      cake
      crowd-sec
      dnsmasq
      firewall
      nat
      networkd
      routing
      unbound
    ];

  };
}    