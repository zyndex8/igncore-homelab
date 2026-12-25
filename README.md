# Homelab server (sanitized reconstruction)

This public-ready repository documents an observed Debian bookworm homelab and provides clean deployment templates. It was built without reading secret-bearing server files. Compose and application configs here are templates, not copies of the live configuration.

## Observed inventory

| Area | Observed running items |
| --- | --- |
| Media automation | Sonarr, Radarr, Bazarr, Prowlarr, qBittorrent, Recyclarr, FlareSolverr, Cleanuparr |
| Media and requests | Jellyfin, Seerr, Suwayomi |
| Home interface | Homepage, WUD |
| Credentials | Vaultwarden |
| Docker support | socket-proxy |
| Host services | Caddy, AdGuard Home, Tailscale, SSH, unattended-upgrades, Docker, containerd, cron, NetworkManager, smartmontools, systemd base services |
| Backup | A custom backup timer and service were present; protected script/unit content was not read |
| Custom tools | A dashboard systemd unit and a `homelabctl` source tree were present; source was not copied |
| Stopped containers | `mc`, Wazuh dashboard/manager/indexer, `hifi-api-setup` |

Observed system timers included apt-daily, apt-daily-upgrade, dpkg-db-backup, logrotate, lynis, systemd-tmpfiles-clean, e2scrub_all, fstrim, and a custom backup timer. Protected custom scripts were inventoried by path only and were not opened. A Navidrome systemd unit file was present but the service was not active during inventory; its config was not read. A Jellyfin systemd drop-in file was present alongside the running container; it was not read.

Observed compose locations: `arr/docker-compose.yml` plus `arr/docker-compose.override.yml`, `homepage/compose.yaml`, `jellyfin/compose.yml`, and `vaultwarden/compose.yml`. Live compose contents were filtered on the server to expose only service names, image references, environment key names, container port numbers, mount targets, and restart policies. Secret values, host-side mount paths, and labels were not returned. The repo files remain clean templates. Three Wazuh compose files were also found. Their contents were not copied. A Recyclarr-vendored upstream fixture was excluded.

## Service table

| Service | State observed | Repo location |
| --- | --- | --- |
| Sonarr, Radarr, Bazarr, Prowlarr, qBittorrent | Running | `services/<name>/` |
| Recyclarr, FlareSolverr, Cleanuparr | Running | `services/<name>/` |
| Jellyfin, Seerr, Suwayomi | Running | `services/<name>/` |
| Homepage, WUD, socket-proxy | Running | `services/<name>/` |
| Vaultwarden | Running | `services/vaultwarden/` |
| Caddy, AdGuard Home, Tailscale, SSH, unattended-upgrades | Running host services | `host/` (templates and notes) |
| Backup timer/service | Present | `host/backup/` |
| Homelab dashboard and homelabctl | Service/source presence observed | `host/custom-tools/` |
| Wazuh | Stopped containers; optional reference only | `optional/wazuh/` |

Image tags reflect the `docker ps` image strings observed on the server where available; `latest` tags can change over time. Each compose file is an independent clean template. Review ports, storage, auth, and reverse-proxy routing before use. Published web ports bind to loopback by default. qBittorrent also has peer ports configured. Avoid exposing administrative interfaces directly to the internet.

## Architecture

```mermaid
flowchart LR
  Client[LAN or private remote client] --> Proxy[Caddy reverse proxy]
  Proxy --> Apps[Service web interfaces on loopback]
  Apps --> Media[(Media storage)]
  Apps --> Secrets[Local app credentials]
  DNS[AdGuard Home] --> Client
  Remote[Tailscale] --> Client
  Docker[Docker Engine] --> Containers[Compose service folders]
  Backup[systemd backup timer] --> Restic[Restic repository]
```

The diagram is a conceptual template. Actual routing, storage, DNS, and backup destinations were not inspected.

## Install

1. Install Debian, Docker Engine with Compose v2, and Caddy or your chosen reverse proxy.
2. Review each `services/*/README.md` and compose file; replace all placeholder values and verify image tags against upstream documentation.
3. Run `./setup.sh` to create a private `.env`. It exits without changes if `.env` already exists. It does not deploy services.
4. Create the persistent directories before starting containers, then set ownership. The Suwayomi image runs as UID/GID `1000:1000` according to its [official Dockerfile](https://github.com/Suwayomi/Suwayomi-Server-docker/blob/main/Dockerfile#L467-L469).
   ```sh
   mkdir -p services/seerr/config services/recyclarr/config services/suwayomi/data
   set -a
   . ./.env
   set +a
   sudo chown 1000:1000 services/seerr/config
   sudo chown "$PUID:$PGID" services/recyclarr/config
   sudo chown 1000:1000 services/suwayomi/data
   ```
5. Create the shared app network once with `docker network create homelab`. If it already exists, leave it in place. This external network is used by Sonarr, Radarr, Bazarr, Prowlarr, qBittorrent, Seerr, FlareSolverr, Recyclarr, Cleanuparr, Jellyfin, and Homepage. The monitoring network is created by the socket-proxy compose project.
6. Start the restricted socket proxy first. Its compose project creates the monitoring network:
   - `docker compose --env-file .env -f services/socket-proxy/compose.yaml up -d`
7. Start WUD and Homepage after socket-proxy:
   - `docker compose --env-file .env -f services/wud/compose.yaml up -d`
   - `docker compose --env-file .env -f services/homepage/compose.yaml up -d`
   Homepage reaches Docker through socket-proxy on the monitoring network; it does not mount `docker.sock` directly.
8. Start other service projects one at a time, for example: `docker compose --env-file .env -f services/sonarr/compose.yaml up -d`. Use the same `docker compose --env-file .env -f ...` form for each compose file.
9. Put admin interfaces behind Caddy and private network access. Use the Caddy template as a starting point, replace every example hostname, and add TLS only after DNS and reachability are configured.
10. Keep `.env`, `data/`, databases, keys, and backups out of Git. Configure each service's first-run account through its own supported UI.

## Hardening

See [HARDENING.md](HARDENING.md) for the verified host security state, unverified items, and generic verification commands.

## Restore notes

Restore service data only from a verified backup and into a stopped service. Restore each service's persistent data directory before starting its compose project. Restore the Restic repository using the actual password file and repository location from your private operations record. Those server values were not accessed or reproduced here. Test restores on a separate host before relying on them.

## Security notes

- No `.env`, credentials, app config, database, log, TLS key, SSH key, Vaultwarden data, or backup archive was read or copied.
- `services/homepage/config/` and `host/caddy/Caddyfile.template` are clearly marked clean templates.
- `.gitignore` excludes environment files, data, databases, logs, keys, and archives. Review `git status --ignored` before publishing.
- The owner reviewed all UFW rules on 2026-12-25. Incoming default is deny; allow sources are the home LAN, a private Docker range, and the owner’s Tailscale devices. Jellyfin `8096/tcp` is allowed from `Anywhere` over IPv4 and IPv6 on `tailscale0` only. Docker-published ports can bypass UFW, and qBittorrent’s peer port is published on all interfaces over TCP and UDP. The owner verified effective SSH settings on 2026-12-25: root, password, and keyboard-interactive login are disabled. The owner also verified that shared Tailscale users can reach only Jellyfin on TCP 8096; no policy file or tailnet identifiers are included. See [HARDENING.md](HARDENING.md).
- Use unique credentials, disable public signups, and restrict administrative routes.

## Validation and known gaps

The live app settings, Caddy routes, Homepage links, host mount paths, backup exclusions/retention, and custom dashboard implementation were intentionally not inspected. The owner reviewed all UFW rules on 2026-12-25; its default incoming policy is deny, and the reviewed source scopes and Jellyfin exception are documented in [HARDENING.md](HARDENING.md). Templates therefore need operator review and are not a byte-for-byte backup. Optional Wazuh links to the official upstream repository without including certs or passwords. Minecraft was skipped because its stopped container had no identified compose file or safe configuration to document.
