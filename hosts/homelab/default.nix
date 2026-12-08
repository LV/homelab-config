{ inputs, ... }:

{
  imports = [
    inputs.rex.nixosModules.default
    ./hardware-configuration.nix
    ../../modules/system/alerting.nix
    ../../modules/system/excalidraw.nix
    ../../modules/system/forgejo.nix
    ../../modules/system/forgejo-runner.nix
    ../../modules/system/grafana.nix
    ../../modules/system/homepage.nix
    ../../modules/system/jellyfin.nix
    ../../modules/system/lid.nix
    ../../modules/system/media.nix
    ../../modules/system/metrics/host.nix
    ../../modules/system/metrics/smart.nix
    ../../modules/system/ntfy.nix
    ../../modules/system/open-webui.nix
    ../../modules/system/prometheus.nix
    ../../modules/system/prowlarr.nix
    ../../modules/system/qbittorrent.nix
    ../../modules/system/radarr.nix
    ../../modules/system/searx.nix
    ../../modules/system/sonarr.nix
    ../../modules/system/syncthing.nix
    ../../modules/system/tailscale-serve.nix
  ];

  boot.loader.grub = {
    enable = true;
    device = "/dev/nvme0n1";
    configurationLimit = 10;
  };

  # Rex runs as a system service under v and is exposed through the host's own
  # tailscaled with Serve, so there is no separate `rex` tailnet device.
  services.rex = {
    enable = true;
    user = "v";
    group = "users";
    socketMode = "0600";
    tailscaleServe = {
      enable = true;
      httpsPort = 7297;
    };
  };

  networking.hostName = "lap-t480-01";

  time.timeZone = "America/New_York";

  # Set to the FIRST NixOS release installed on this machine. Never change it.
  system.stateVersion = "26.05";
}
