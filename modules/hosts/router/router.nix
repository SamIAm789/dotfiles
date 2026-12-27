{
  flake.modules.nixos.router-profile =
  {
    config,
    lib,
    ...
  }:
  let
    cfg = config.router;
  in
  {
    networking = {
      useDHCP = false;
      interfaces.${cfg.wanInterface}.useDHCP = true;
      networkmanager.enable = lib.mkForce false;
    };

    boot.kernel.sysctl = {
      "net.ipv4.conf.all.forwarding" = true;
      "net.ipv6.conf.all.forwarding" = false;
    };
  };
}
