{ inputs, pkgs, ... }:

{
  home = {
    packages = [ inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default ];

    # Only AGENTS.md and skills/: Pi writes to settings.json itself (deviceId, changelog version).
    file.".pi/agent/AGENTS.md".source = inputs.dotfiles + "/config/pi/AGENTS.md";
    file.".pi/agent/skills".source = inputs.dotfiles + "/config/pi/skills";
  };
}
