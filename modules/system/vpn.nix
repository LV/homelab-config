{ inputs, ... }:

{
  imports = [ inputs.vpn-confinement.nixosModules.default ];

  # Shared Mullvad WireGuard namespace. Confined services (qBittorrent, Prowlarr)
  # add their own portMappings/allowedEgress, and host services they call
  # (Sonarr, Radarr) bind to bridgeAddress.
  vpnNamespaces.mullvad = {
    enable = true;
    wireguardConfigFile = "/var/lib/secrets/mullvad-wg.conf";
    namespaceAddress = "192.168.15.1";
    bridgeAddress = "192.168.15.5";
    # No outside sources: the host reaches the namespace over the bridge, and
    # the tailnet goes through Serve
    allowedIngress = [ ];
  };
}
