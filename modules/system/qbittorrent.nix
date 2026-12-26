{ config, ... }:

let
  mullvad = config.vpnNamespaces.mullvad;
in
{
  # A mapping is the only way to open its `to` port in the namespace's own
  # firewall, which the host (Serve, Sonarr, Radarr) needs. Its `from` port
  # is deliberately unused: a host-side forward on 8090 would catch
  # tailnet traffic before Serve sees it
  vpnNamespaces.mullvad.portMappings = [
    {
      from = 18090;
      to = 8090;
    }
  ];

  homelab.tailscaleServe.qbittorrent = {
    port = 8090;
    target = "http://${mullvad.namespaceAddress}:8090";
  };

  services.qbittorrent = {
    enable = true;
    webuiPort = 8090;
    extraArgs = [ "--confirm-legal-notice" ];
  };

  systemd.services.qbittorrent = {
    vpnConfinement = {
      enable = true;
      vpnNamespace = "mullvad";
    };
    serviceConfig.UMask = "0002";
  };

  users.users.qbittorrent.extraGroups = [ "media" ];
}
