# headscale-wrapper

Public wrapper image over the official distroless `docker.io/headscale/headscale`
image, adding busybox shell applets and an entrypoint that materializes
`config.yaml` and `policy.hujson` from environment variables.

Published to `ghcr.io/zodo-dev/headscale:v0.29.8-1` by GitHub Actions.

Based on the Quave ONE Headscale wrapper layout; the upstream image is pinned to
`v0.29.8` (fixes the Cap-version/handshake bug in v0.29.2).
