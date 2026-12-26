{ pkgs, ... }:

let
  # VictoriaDynamics identity, applied by the `includes` entry below.
  workEmail = "luis@victoriadynamics.com";
in
{
  imports = [
    ../../modules/home/notify.nix
    ../../modules/home/clipboard.nix
    ../../modules/home/dotfiles.nix
    ../../modules/home/agents.nix
    ../../modules/home/claude-code.nix
    ../../modules/home/codex.nix
    ../../modules/home/antigravity-cli.nix
    ../../modules/home/pi.nix
    ../../modules/home/tmux.nix
    ../../modules/home/neovim.nix
    ../../modules/home/go.nix
  ];

  home = {
    # First Home Manager release used for this home. Do not bump on updates.
    stateVersion = "26.05";

    packages = with pkgs; [
      delta
      gnumake
      glow
      lazygit
      nodejs
      python3
      ripgrep
      tree
      uv
    ];

    sessionPath = [ "$HOME/.local/bin" ];
  };

  programs = {
    bash = {
      enable = true;
      # Keep NixOS's existing Bash package, completion, and history/shopt defaults.
      package = null;
      enableCompletion = false;
      historySize = null;
      historyFileSize = null;
      shellOptions = [ ];
      initExtra = ''
        # Keep bat within the Linux console's 16-color palette.
        if [[ "$TERM" == linux ]]; then
          export BAT_THEME=ansi
        fi
      '';
    };

    bat.enable = true;

    fzf = {
      enable = true;
      enableBashIntegration = true;
    };

    gh.enable = true;

    git = {
      enable = true;
      settings = {
        init.defaultBranch = "main";
        user = {
          name = "Luis Victoria";
          email = "v@luis.vi";
        };
      };

      # Per-directory overrides. A trailing `/` means the directory and
      # everything below it, since Git appends `**` to the pattern.
      includes = [
        {
          condition = "gitdir:~/Dev/VictoriaDynamics/";
          contents.user.email = workEmail;
        }
      ];
    };
  };
}
