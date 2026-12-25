# vaultwarden

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `vaultwarden/server:latest`.

- Persistent app data: `./data` mounted at `/data`.
- Web UI: host loopback port 8222 to container port 80.
- Uses its Compose project network; it does not join external `homelab`.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
