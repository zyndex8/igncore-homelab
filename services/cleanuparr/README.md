# cleanuparr

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/cleanuparr/cleanuparr:latest`.

- Persistent app config: `./config` mounted at `/config`. Media: `${MEDIA_ROOT:-/srv/media}` mounted at `/data`.
- Web UI: host loopback port 11011 to container port 11011.
- Joins external `homelab` network.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
