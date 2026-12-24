{ inputs, pkgs, ... }:

{
  # Leave settings unmanaged: agy and its Nix sandbox wrapper write to settings.json.
  programs.antigravity-cli = {
    enable = true;
    package = inputs.antigravity-cli.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli;
  };

  # The binary lives in the read-only Nix store; updates come from `nix flake update`.
  home.sessionVariables.AGY_CLI_DISABLE_AUTO_UPDATE = "1";
}
