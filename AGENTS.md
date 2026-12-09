# Repository guide

This flake manages the `homelab` NixOS host and its Home Manager users. The configuration is intentionally modular: where an option belongs is part of the design, not merely a matter of taste.

## Preserve module boundaries

- Give each distinct system service, application, or user tool its own module in `modules/system/` or `modules/home/`. Follow the nearest existing module.
- **Do not put a feature's configuration directly in a host, common, or user composition file just because that feature is enabled by default.** Those files select and compose modules; they are not a substitute for one.
- Keep a feature's third-party module imports, service options, systemd overrides, firewall rules, storage rules, and Tailscale Serve exposure in its feature module unless they genuinely belong to shared infrastructure. For example, `modules/system/rex.nix` owns both its vendor import and `services.rex`; `hosts/homelab/default.nix` only imports that module.
- Wire feature modules into the appropriate host or user explicitly. There is no automatic discovery under `modules/`, and importing a module is how an existing configuration opts into it.
- Put shared behavior in a reusable module rather than copying it into several composition files. Do not enable a Home Manager module for every user merely because `v` currently uses it.
- Preserve cohesive existing modules; do not mechanically split every option into a separate file. Small supporting modules such as `media.nix`, `tailscale-serve.nix`, and the metrics modules are part of the design.

## Directory and file ownership

| Path | Purpose and expected contents |
| --- | --- |
| `flake.nix` | Flake inputs, the `homelab` system composition, formatter, and development shell. Add external dependencies here, then import their modules in the feature module that needs them. |
| `flake.lock` | Generated input pins. Change through the Nix flake update commands, not by hand. |
| `common/configuration.nix` | Baseline NixOS settings and imports needed by every host, such as Nix, SSH, locale, and baseline packages. Host-specific services and applications do not belong here. |
| `hosts/<host>/default.nix` | One host's composition and identity: hardware and system-module imports, boot settings, hostname, time zone, and `system.stateVersion`. Do not add application or service implementation blocks here. |
| `hosts/<host>/hardware-configuration.nix` | Generated, machine-specific hardware and filesystem configuration. Keep host-specific application configuration out of it. |
| `modules/system/*.nix` | Self-contained NixOS features: services, containers, privileged helpers, networking, storage, and their supporting configuration. A new homelab application normally starts here and is then imported by `hosts/homelab/default.nix`. |
| `modules/system/metrics/*.nix` | Per-source exporters, Prometheus scrape configuration, alert rules, and Grafana dashboards. Keep telemetry for a source with that source's metrics module; the Prometheus server itself stays in `prometheus.nix`. |
| `modules/home/*.nix` | Reusable Home Manager features: user packages, program settings, home files, and user services. Import them explicitly from each user's `home.nix`. |
| `users/default.nix` | The account/Home Manager loader. Every immediate subdirectory under `users/` is loaded as a normal user account and must contain `default.nix` and `home.nix`. Only create directories for actual users, and do not add individual users' settings to this loader. |
| `users/<name>/default.nix` | NixOS account identity: UID when needed, groups, SSH keys, and lingering. Do not put personal packages or program configuration here. |
| `users/<name>/home.nix` | That user's Home Manager composition and genuinely user-specific settings: home-module imports, personal packages, shell settings, and `home.stateVersion`. Reusable tools belong in `modules/home/`. |
| `scripts/` | Standalone helper programs referenced by modules, not a place for NixOS or Home Manager configuration. |
| `tests/` | Focused test programs and fixtures. Add or update relevant tests when changing tested behavior. |
| `docs/` | Operating instructions, service-specific notes, secrets locations, naming and port registries, and plans. Update the relevant documentation when changing behavior or operational procedures. |
| `.forgejo/workflows/` | Forgejo CI build and lint definitions. Keep local validation consistent with these jobs. |
| `Makefile` | Rebuild, formatting, lint, and flake-update entry points. |

Service accounts belong with their system service modules, not under `users/`.

## Cross-cutting conventions

- Follow the binding and exposure rules in `docs/naming-schema.md`, including its documented Unix-socket and VPN namespace/bridge exceptions. Applications normally bind to localhost and use `homelab.tailscaleServe`; do not expose a new service directly to the LAN or public Internet without an explicit request.
- Add an application to the port registry in `docs/naming-schema.md` before deploying it, and avoid ports already registered there.
- Secrets stay on the server in the locations documented in `docs/secrets.md`. Never commit secret values or generated credentials. Never read secret contents during Nix evaluation or derivation builds, interpolate them into generated configuration, or reference secret files with Nix path literals: these can copy secrets into the world-readable Nix store. Consume them at runtime through file-based options, `environmentFile`, or systemd credentials, passing runtime paths as strings, as documented in `docs/secrets.md`.
- Preserve `system.stateVersion` and each user's `home.stateVersion`; these are installation baselines, not versions to bump during upgrades.
- Use Conventional Commits if asked to commit. Do not commit or deploy changes unless explicitly asked.

## Validation

For Nix changes, run:

```sh
make fmt
make lint
nix build --no-link .#nixosConfigurations.homelab.config.system.build.toplevel
```

`make lint` checks formatting, Statix, deadnix, and the flake. The build command matches CI. Run focused tests under `tests/` when they cover the changed area. Add new files to the Git index with `git add`, or mark them intent-to-add with `git add -N`, before flake evaluation; neither requires committing them.

`make test` activates a configuration without making it the boot default. It remains active until another activation or reboot; rebooting returns to the boot default. `make switch` activates it persistently. Do not run either without an explicit request to change the running system.
