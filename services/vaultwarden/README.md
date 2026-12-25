# vaultwarden

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `vaultwarden/server:latest`.

Review the image documentation, storage paths, permissions, and authentication before deployment. Persistent app state is under this service folder's `config/` (or `data/` for Vaultwarden); create and protect it locally. Web UI ports bind to loopback where a web port is defined. Configure reverse proxy access separately. The host UI port is `8222` and binds to loopback. The compose file contains no production credentials.
