# flaresolverr

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/flaresolverr/flaresolverr:latest`.

- No persistent config or data bind mount.
- No host port is published; the API is available to containers on `homelab` at container port 8191.
- Joins external `homelab` network.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.
