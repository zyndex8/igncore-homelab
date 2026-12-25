# flaresolverr

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/flaresolverr/flaresolverr:latest`.

Review the image documentation, storage paths, permissions, and authentication before deployment. Persistent app state is under this service folder's `config/` (or `data/` for Vaultwarden); create and protect it locally. No host port is published; other services can reach it over the external `homelab` network. Configure reverse proxy access separately. The compose file contains no production credentials.

This compose project joins the external `homelab` Docker network for service-to-service communication. Create that network once before deployment.
