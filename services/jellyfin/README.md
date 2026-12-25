# jellyfin

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `jellyfin/jellyfin:12.4`.

- Persistent app config: `./config` mounted at `/config`. Media: `${MEDIA_ROOT:-/srv/media}` mounted at `/media`.
- Web UI: host loopback port 8096 to container port 8096.
- Joins external `homelab` network.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
