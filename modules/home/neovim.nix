{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  nvimDotfiles = inputs.dotfiles + "/config/nvim";
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true; # EDITOR/VISUAL = nvim

    # `telescope-fzf-native` builds with `make`, treesitter compiles parsers
    # with `cc`, and lazy.nvim clones plugins with `git`. Keep them on the
    # wrapper's PATH instead of relying on the caller's environment.
    extraPackages = with pkgs; [
      gcc
      gnumake
      git
    ];

    # The dotfiles' `init.lua` is only `require("config")`. Home Manager owns
    # `~/.config/nvim/init.lua` so `clipboard.nix` can append its config; the
    # directories `require` loads come from the dotfiles checkout below.
    initLua = ''
      -- The homelab console (TERM=linux) only has 16 colors.
      vim.o.termguicolors = vim.env.TERM ~= "linux"
    ''
    + builtins.readFile (nvimDotfiles + "/init.lua");
  };

  xdg.configFile = {
    "nvim/lua".source = nvimDotfiles + "/lua";
    "nvim/queries".source = nvimDotfiles + "/queries";
  };

  # lazy.nvim writes its lockfile to `$XDG_CONFIG_HOME/nvim/lazy-lock.json`,
  # which a read-only Nix store symlink cannot support. Seed a writable copy on
  # every activation so plugins stay on the versions the dotfiles were tested
  # with: `lua/plugins/treesitter.lua` requires `nvim-treesitter` at `42fc28b`,
  # and current `main` dropped `nvim-treesitter.configs`.
  home.activation.seedNvimLock = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${pkgs.coreutils}/bin/install -Dm0644 ${nvimDotfiles}/lazy-lock.json \
      "$HOME/.config/nvim/lazy-lock.json"
  '';
}
