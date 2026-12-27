{
  inputs,
  self,
  ...
}:
{
  flake.modules.nixos.router = {

    imports = with inputs.self.modules.nixos;
    [
      cake
      crowdsec
      dnsmasq
      router-firewall
      unbound
    ];

  };
}
