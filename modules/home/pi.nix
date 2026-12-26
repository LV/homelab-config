{ inputs, pkgs, ... }:

{
  # Leave ~/.pi/agent/settings.json unmanaged: Pi writes to it itself (deviceId, changelog version).
  # Shared AGENTS.md and skills live in modules/home/agents.nix.
  home.packages = [ inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
