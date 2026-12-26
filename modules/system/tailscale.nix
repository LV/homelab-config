{ config, lib, ... }:

{
  options.homelab = {
    tailnetDomain = lib.mkOption {
      type = lib.types.str;
      default = "gentoo-fahrenheit.ts.net";
      description = "Tailnet MagicDNS domain suffix.";
    };

    tailnetHost = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = "${config.networking.hostName}.${config.homelab.tailnetDomain}";
      description = "Full MagicDNS hostname for this node.";
    };
  };

  config = {
    services.tailscale = {
      enable = true;
      openFirewall = true; # lets devices connect directly instead of through a relay
    };

    networking.firewall.trustedInterfaces = [ "tailscale0" ];
  };
}
