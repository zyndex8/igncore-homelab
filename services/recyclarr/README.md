# recyclarr

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/recyclarr/recyclarr:8`.

- Persistent app config: `./config` mounted at `/config`.
- No web UI or host-published port.
- Joins external `homelab` network. Runs as the configured `${PUID}:${PGID}` user.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
