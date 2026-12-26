{ config, lib, ... }:

let
  bridgeAddress = config.vpnNamespaces.mullvad.bridgeAddress;
in
{
  # Listens only on the VPN bridge, where Prowlarr (inside the namespace)
  # calls it; the tailnet reaches it through Serve
  services.sonarr = {
    enable = true;
    settings.server = {
      bindaddress = bridgeAddress;
      # Honor Tailscale Serve's forwarded HTTPS scheme on the VPN bridge.
      trustedNetworks = "${bridgeAddress}/32";
    };
  };

  homelab.tailscaleServe.sonarr = {
    port = 8989;
    target = "http://${bridgeAddress}:8989";
  };

  networking.firewall.interfaces.mullvad-br.allowedTCPPorts = [ 8989 ];

  users.users.sonarr.extraGroups = [ "media" ];
  systemd.services.sonarr = {
    # The bridge address must exist before it can bind to it
    after = [ "mullvad.service" ];
    wants = [ "mullvad.service" ];
    serviceConfig.UMask = lib.mkForce "0002";
  };
}
