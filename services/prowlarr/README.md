# prowlarr

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `lscr.io/linuxserver/prowlarr:latest`.

- Persistent app config: `./config` mounted at `/config`.
- Web UI: host loopback port 9696 to container port 9696.
- Joins external `homelab` network.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
