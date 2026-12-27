
{
  flake.modules.nixos.cake = {
    config,
    pkgs,
    ...
  }:
    let
      # Bandwidth in kbit/s, with headroom
      download = 95000;
      upload = 19000;

      cfg = config.router;
      wan = cfg.wanInterface;
    in
    {
      boot.kernelModules = [
        "sch_cake"
        "ifb"
      ];

      systemd.services.cake-wan = {
        description = "Configure CAKE traffic shaping on WAN";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];

        path = [ pkgs.iproute2 ];

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };

        script = ''
          # Upload shaping directly on WAN egress
          tc qdisc replace dev ${wan} root cake \
            bandwidth ${toString upload}kbit \
            overhead 18 \
            nat \
            triple-isolate \
            ack-filter-aggressive

          # Create and enable IFB for download shaping
          ip link add ifb-wan type ifb 2>/dev/null || true
          ip link set dev ifb-wan up

          # Redirect WAN ingress traffic to IFB
          tc qdisc replace dev ${wan} handle ffff: ingress
          tc filter replace dev ${wan} parent ffff: protocol all \
            u32 match u32 0 0 \
            action mirred egress redirect dev ifb-wan

          # Shape download traffic
          tc qdisc replace dev ifb-wan root cake \
            bandwidth ${toString download}kbit \
            overhead 18 \
            nat \
            triple-isolate
        '';
      };
    };
}
