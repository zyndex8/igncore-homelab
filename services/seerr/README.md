# seerr

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `seerr/seerr:latest`.

- Persistent app config: `./config` mounted at `/app/config`.
- Web UI: host loopback port 5055 to container port 5055.
- Joins external `homelab` network.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
