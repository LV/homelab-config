# Bootstrap

_Manual steps on a fresh install, for tools that install themselves outside
Nix. Everything else comes from `make switch`._

## Before you start

Run `make switch` once; it applies NixOS and Home Manager together. Then log
out and back in: Home Manager adds `~/.local/bin` to your login PATH, while
NixOS provides `nix-ld` for prebuilt Linux binaries. Existing tmux servers keep
the old environment; save your work before restarting them with `tmux kill-server`.

See [users.md](users.md) for user configuration and dotfile conflict handling.

## Claude Code

- **Path:** `~/.local/bin/claude`
- **Updates:** itself, in the background

```bash
curl -fsSL https://claude.ai/install.sh | bash
claude   # sign in on first run
```

## GitHub CLI

- **Installed by:** Home Manager (`programs.gh`)
- **Auth:** `~/.config/gh/hosts.yml`, not managed by Nix

```bash
gh auth login   # GitHub.com → SSH → skip key upload → web browser
```

No browser on the host: open https://github.com/login/device elsewhere and
enter the one-time code. A closing `config.yml: read-only file system` error is
expected: Home Manager owns that file, and the login is still saved. Set `gh`
options in `programs.gh.settings`, not with `gh config set`.

## Antigravity CLI

- **Installed by:** Home Manager (`programs.antigravity-cli`)
- **Auth:** Google account via `agy login --no-browser`; not managed by Nix

```bash
agy login --no-browser   # open the printed URL in a browser elsewhere, paste the code back
agy login --status
```

To bill against a personal Gemini API key instead, set `modelProvider` to
`"gemini"` in `~/.gemini/antigravity-cli/settings.json` and export
`GEMINI_API_KEY` at runtime (see [the docs](https://antigravity.google/docs/install#using-a-gemini-api-key)).

On first launch, the wrapper adds read-only Nix store and profile rules to
`permissions.allow` in `~/.gemini/antigravity-cli/settings.json` so `agy`'s
Linux sandbox can run Nix binaries. To also allow `nix` commands (e.g.
`make lint`, `nix build`) inside the sandbox, replace `read_file(/nix/store)`
and `read_file(/nix/var/nix/profiles)` with `read_file(/nix)`.

## Verify

```bash
which claude   # in ~/.local/bin
claude --version
gh auth status
agy --version
agy login --status
```
