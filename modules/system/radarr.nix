{ config, lib, ... }:

let
  bridgeAddress = config.vpnNamespaces.mullvad.bridgeAddress;
in
{
  # Listens only on the VPN bridge, where Prowlarr (inside the namespace)
  # calls it; the tailnet reaches it through Serve
  services.radarr = {
    enable = true;
    settings.server = {
      bindaddress = bridgeAddress;
      # Honor Tailscale Serve's forwarded HTTPS scheme on the VPN bridge.
      trustedNetworks = "${bridgeAddress}/32";
    };
  };

  homelab.tailscaleServe.radarr = {
    port = 7878;
    target = "http://${bridgeAddress}:7878";
  };

  networking.firewall.interfaces.mullvad-br.allowedTCPPorts = [ 7878 ];

  users.users.radarr.extraGroups = [ "media" ];
  systemd.services.radarr = {
    # The bridge address must exist before it can bind to it
    after = [ "mullvad.service" ];
    wants = [ "mullvad.service" ];
    serviceConfig.UMask = lib.mkForce "0002";
  };
}
