{ config, ... }:

{
  programs.go = {
    enable = true; # Also installs pkgs.go.
    # Written to ~/.config/go/env, which every `go` invocation reads.
    env = {
      # Module cache and everything else Go writes: ~/.cache/go/pkg/mod.
      GOPATH = "${config.xdg.cacheHome}/go";
      # Keep `go install` binaries out of the cache; already on PATH.
      GOBIN = "${config.home.homeDirectory}/.local/bin";
    };
  };
}
