# homepage

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/gethomepage/homepage:v2.9.1`.

Review the image documentation, storage paths, permissions, and authentication before deployment. Persistent app state is under this service folder's `config/` (or `data/` for Vaultwarden); create and protect it locally. Web UI ports bind to loopback where a web port is defined. Configure reverse proxy access separately. The compose file contains no production credentials.

This compose project joins the external `homelab` Docker network for service-to-service communication. Create that network once before deployment.
Homepage configuration is a clean template. It connects to Docker through socket-proxy on the private monitoring network; it does not mount the Docker socket. The config bind mount is writable for the application.
