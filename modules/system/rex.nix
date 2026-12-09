{ inputs, ... }:

{
  imports = [ inputs.rex.nixosModules.default ];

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
}
