# Syncthing

Syncthing runs as a system service under `v` (`modules/system/syncthing.nix`),
with its GUI bound to `127.0.0.1:8384` and published over Tailscale Serve:

```
https://lap-t480-01.gentoo-fahrenheit.ts.net:8384
```

The GUI password lives in `/var/lib/secrets/syncthing-gui-password` (see
[secrets.md](secrets.md#syncthing)); `tailscale-serve-syncthing` waits for
`syncthing-init.service` so the GUI is never exposed before the password is
set.

Fallback over SSH if Tailscale Serve is unavailable:

```sh
ssh -L 8385:localhost:8384 homelab   # server GUI at http://localhost:8385
```
