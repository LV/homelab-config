# Secrets

_Stored on the server only, never in this repo._

## ntfy

### ntfy users and tokens

- **Path:** `/var/lib/secrets/ntfy.env`
- **What:** ntfy user (bcrypt password hash, admin role) and an access token for scripts
- **Used by:** `ntfy` module (`services.ntfy-sh.environmentFile`)

```bash
ntfy user hash        # prompts for a password, prints a $2a$... hash
ntfy token generate   # prints a random tk_... token

sudo install -d -m 700 /var/lib/secrets
sudo sh -c 'umask 077; cat > /var/lib/secrets/ntfy.env'
# paste the lines below with real values, Enter, Ctrl+D
```

```
NTFY_AUTH_USERS='v:$2a$10$...:admin'
NTFY_AUTH_TOKENS='v:tk_...:scripts'
```

Keep the single quotes: the hash contains `$` characters.

### ntfy token for `notify`

- **Path:** `~/.config/ntfy/token` (user `v`)
- **What:** the ntfy access token from `/var/lib/secrets/ntfy.env`
- **Used by:** the `notify` command

```bash
mkdir -p ~/.config/ntfy
(umask 077; read -rs t; printf '%s\n' "$t" > ~/.config/ntfy/token)
# paste token, Enter
```

### alertmanager-ntfy token

- **Path:** `/var/lib/secrets/alertmanager-ntfy.yml`
- **What:** the ntfy access token from `/var/lib/secrets/ntfy.env`, as a YAML
  snippet merged into the bridge's config
- **Used by:** `alerting` module (`services.prometheus.alertmanager-ntfy.extraConfigFiles`)

```bash
sudo sh -c 'umask 077; cat > /var/lib/secrets/alertmanager-ntfy.yml'
# paste the lines below with the real token, Enter, Ctrl+D
```

```yaml
ntfy:
  auth:
    token: tk_...
```

## healthchecks.io ping URL

- **Path:** `/var/lib/secrets/healthchecks-url`
- **What:** the ping URL of the `lap-t480-01-watchdog` check
  (`https://hc-ping.com/<uuid>`), alone on one line
- **Used by:** `alerting` module (systemd credential `healthchecks-url`)

```bash
sudo sh -c 'umask 077; cat > /var/lib/secrets/healthchecks-url'
# paste URL, Enter, Ctrl+D
```

The check's ntfy.sh topic is a secret too, but nothing here needs it: it
lives only in healthchecks.io and the ntfy app. Never commit it.

## Forgejo runner

- **Path:** `/var/lib/secrets/forgejo-runner-token`
- **What:** the runner's token, alone on one line (no `TOKEN=`)
- **Used by:** `forgejo-runner` module (systemd credential `token`)

In Forgejo: Site administration → Actions → Runners → Create new runner
(name `lap-t480-01`). It shows a UUID and a token. The UUID goes in
`modules/system/forgejo-runner.nix` (not secret); the token goes here:

```bash
sudo sh -c 'umask 077; cat > /var/lib/secrets/forgejo-runner-token'
# paste token, Enter, Ctrl+D
```

## Mullvad WireGuard config

- **Path:** `/var/lib/secrets/mullvad-wg.conf`
- **What:** Full WireGuard config from mullvad.net (Linux, us-nyc-wg-002,
  no kill switch, no content blocking). Must include `DNS = 10.64.0.1`
- **Used by:** `vpn` module (VPN-Confinement namespace `mullvad`)

```bash
sudo sh -c 'umask 077; cat > /var/lib/secrets/mullvad-wg.conf'
# paste full .conf contents, Enter, Ctrl+D
```

## Grafana

- **Paths:** `/var/lib/secrets/grafana-admin-password`, `/var/lib/secrets/grafana-secret-key`
- **What:** the initial password for Grafana's admin user (`v`), and the key Grafana
  encrypts stored credentials with
- **Used by:** `grafana` module (passed to `grafana.service` as systemd credentials)

Both are generated automatically by `grafana-secrets.service` the first time
Grafana starts; nothing to create by hand. Existing files are never overwritten.

```bash
sudo cat /var/lib/secrets/grafana-admin-password   # log in as v
```

The password file is only the **initial** password: Grafana applies it once,
when it creates the admin user. After changing the password in the UI, the
file is stale. Never change or delete the secret key, or Grafana can no longer
decrypt data it stored. Back up both files together with `/var/lib/grafana`.

## Open WebUI

- **Path:** `/var/lib/secrets/open-webui.env`
- **What:** the OpenCode Go API key, the key Open WebUI signs sessions with,
  and the password for the first admin account
- **Used by:** `open-webui` module (`services.open-webui.environmentFile`)

Three variables in one file. Generate the two keys here and paste the Go key;
Pi already holds one, in `~/.pi/agent/auth.json`, and a dedicated workspace key
from the OpenCode console works just as well.

```bash
python3 -c 'import json; print(json.load(open("/home/v/.pi/agent/auth.json"))["opencode-go"]["key"])'
od -An -tx1 -N32 /dev/urandom | tr -d ' \n'   # WEBUI_SECRET_KEY
head -c 24 /dev/urandom | base64 -w0          # WEBUI_ADMIN_PASSWORD
```

No `openssl` on this host, hence `od` and `base64`; `openssl rand -hex 32`
produces the same shape of value where it is installed.

```bash
sudo install -d -m 700 /var/lib/secrets
sudo sh -c 'umask 077; cat > /var/lib/secrets/open-webui.env'
# paste the three lines, Enter, Ctrl+D:
OPENAI_API_KEYS=<oc_sk_...>
WEBUI_SECRET_KEY=<hex>
WEBUI_ADMIN_PASSWORD=<password>
```

Keep the admin password somewhere else before you close the terminal: like
Grafana's, it is applied **once**, when the account is created, and the file is
stale afterwards. `WEBUI_SECRET_KEY` is the opposite: change it and every
session is invalidated. `OPENAI_API_KEYS` is a `;`-separated list, one key per
provider, in the same order as `OPENAI_API_BASE_URLS` in the module.

The service fails to start if this file is missing; chat also needs it, since
the admin account is created from it on first run. The account is
`v@homelab.local`, set by `WEBUI_ADMIN_EMAIL` in the module.

## SearXNG

- **Path:** `/var/lib/secrets/searxng.env`
- **What:** the key SearXNG signs cookies and rate-limit tokens with
- **Used by:** `searx` module (`services.searx.environmentFile`, substituted
  into `settings.yml` by `searx-init`)

Any random hex string works; it never leaves the host.

```bash
od -An -tx1 -N32 /dev/urandom | tr -d ' \n'   # copy the output
sudo sh -c 'umask 077; cat > /var/lib/secrets/searxng.env'
SEARXNG_SECRET_KEY=<paste>
```

Hex only: the value is substituted into a JSON document, so quotes or `$`
characters would break the settings file.

## Syncthing

- **Path:** `/var/lib/secrets/syncthing-gui-password`
- **What:** the GUI password for user `v`, alone on one line (hashed and set via
  the REST API by `syncthing-init.service`)
- **Used by:** `syncthing` module (systemd credential `gui-password`)

```bash
sudo install -d -m 700 /var/lib/secrets
sudo sh -c 'umask 077; cat > /var/lib/secrets/syncthing-gui-password'
# enter chosen password, Enter, Ctrl+D
```
