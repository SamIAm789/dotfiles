{
  flake.modules.nixos.router-profile =
  {
    config,
    ...
  }:
  let
    cfg = config.router;
  in
  {
    networking.nat = {
      enable = true;
      externalInterface = cfg.wanInterface;
      internalInterfaces = [ cfg.lanInterface ];
    };
  };
}
