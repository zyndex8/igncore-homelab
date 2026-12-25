# suwayomi

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/suwayomi/tachidesk:stable`.

- Persistent app data: `./data` mounted at `/home/suwayomi/.local/share/Tachidesk`.
- Web UI: host loopback port 4567 to container port 4567.
- Uses its Compose project network; it does not join external `homelab`.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
