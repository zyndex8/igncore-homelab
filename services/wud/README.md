# wud

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/getwud/wud:9.5.0`.

- Persistent WUD state: `./data` mounted at `/store`.
- Web UI: host loopback port 3001 to container port 3000.
- Joins the private monitoring network with socket-proxy; it does not join external `homelab`.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
