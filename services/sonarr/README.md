# sonarr

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `lscr.io/linuxserver/sonarr:latest`.

- Persistent app config: `./config` mounted at `/config`. Media: `${MEDIA_ROOT:-/srv/media}` mounted at `/data`.
- Web UI: host loopback port 8989 to container port 8989.
- Joins external `homelab` network.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
