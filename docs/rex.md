# Rex

Rex runs as a system service on `lap-t480-01` under `v`, with state in
`/var/lib/rex`. Tailscale Serve publishes it on the host's own tailnet node:

```
https://lap-t480-01.gentoo-fahrenheit.ts.net:7297
```

`modules/system/rex.nix` holds the configuration. There is no separate
`rex` tailnet device. The vendor flake is unfree; it allows only `rex`.

## Access

- Mac and iOS: Add Remote Host → the URL above.
- Serve forwards identified tailnet HTTPS to `/run/rex/serve.sock`; Rex admits
  the node owner by default.
- 7297 is a tailnet HTTPS port only. Rex has no TCP listener and needs no
  firewall change.
- SSH + tmux remain the fallback (`ssh://homelab`).

Rex for iOS has no notification settings; macOS notifications, sounds, and Dock
badges are Mac-only. `ntfy`/`notify` remains the alerting path.

## State and sockets

| | |
|---|---|
| State | `/var/lib/rex` (`servers/<id>/snapshot`) |
| Primary socket | `/run/rex/server.sock` |
| Serve socket | `/run/rex/serve.sock` |

`rex` commands find `/run/rex/server.sock` without `-S`.

## Lifecycle

The service starts at boot and follows its unit:

- `make switch` restarts it when the unit changes (a Rex upgrade or a
  `services.rex` change); unrelated rebuilds leave it running.
- On restart, tabs, panes, and labels return. Pi and Claude Code resume; Codex
  returns as a shell in the same directory. In-flight commands do not survive.
- `rex server stop --discard` deletes the saved sessions.

## Upgrading

```sh
nix flake update rex
make switch
```

The lock pins the release, and the switch restarts the service. Schedule
upgrades as disruptive.

## Agents

`rex skill setup` is manual. Run it with `--dry-run` first: Home Manager owns
`~/.pi/agent/AGENTS.md` and individual dotfiles skill links under
`~/.agents/skills/`, `~/.claude/skills/`, and `~/.gemini/config/skills/`,
while leaving the parent `skills/` directories writable for tools like `rex`.

## Removing

Remove `../../modules/system/rex.nix` from `hosts/homelab/default.nix`, then
`make switch`. `/var/lib/rex` remains until deleted.
