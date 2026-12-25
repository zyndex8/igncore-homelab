# qbittorrent

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `lscr.io/linuxserver/qbittorrent:latest`.

- Persistent app config: `./config` mounted at `/config`. Download data: `${MEDIA_ROOT:-/srv/media}` mounted at `/data`.
- Web UI: host loopback port 8080 to container port 8080. Peer traffic: host port 6881 to container port 6881 over TCP and UDP, published on all interfaces.
- Joins external `homelab` network.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
