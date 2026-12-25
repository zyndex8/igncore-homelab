# homepage

Observed running on the server. This is a clean template, not the live compose/config. Image reference observed: `ghcr.io/gethomepage/homepage:v2.9.1`.

- Persistent app config: `./config` mounted at `/app/config` with a writable bind mount.
- Web UI: host loopback port 3000 to container port 3000.
- Joins external `homelab` and private monitoring networks. Docker status connects through socket-proxy on the monitoring network; no direct Docker socket mount.

Review the image documentation, permissions, and authentication before deployment. The compose template contains no production credentials.

Never put real API keys, tokens, or credentials directly in Homepage YAML files. Use placeholders such as `{{HOMEPAGE_VAR_API_KEY}}`, pass the matching variable into the container, and keep its real value only in the ignored local `.env` file. Homepage substitutes `{{HOMEPAGE_VAR_*}}` placeholders at runtime.
