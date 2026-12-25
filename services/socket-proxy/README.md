# socket-proxy

Observed running. This is a clean template exposing a restricted Docker API through a read-only Docker socket mount inside the container.

- No persistent config or data bind mount.
- No host port is published; the proxy API is available only on the private monitoring network at container port 2375.
- WUD and Homepage connect over the monitoring network. Homepage does not mount `docker.sock` directly.

Review the allowed API flags and network membership before use; never publish the proxy port to the host or internet.
