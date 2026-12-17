# Stage 1: pull busybox (statically linked against musl, ~1MB).
# Provides /bin/busybox and all applet symlinks: sh, ls, cat, ps, grep, chown, mkdir, etc.
FROM docker.io/library/busybox:1.37-musl AS shell

# Stage 2: official headscale image (distroless) + shell drop-in + non-root user.
FROM docker.io/headscale/headscale:v0.29.8

COPY --from=shell /bin/ /bin/

# UID 65532 is the standard "nonroot" UID used by distroless images.
#
# Baked-in defaults — overridable at runtime via HEADSCALE_CONFIG / HEADSCALE_POLICY
# env vars (see entrypoint.sh).
#COPY --chown=65532:65532 config.yaml    /etc/headscale/config.yaml
#COPY --chown=65532:65532 policy.hujson  /etc/headscale/policy.hujson
COPY --chown=65532:65532 entrypoint.sh  /entrypoint.sh

# Pre-create writable dirs for runtime state and the CLI unix socket.
# /etc/headscale must be writable by the runtime user so the entrypoint can
# overwrite the baked-in files when env-var overrides are supplied.
# The persistent volume mounted at /var/lib/headscale must also be owned by 65532
# (configure on the platform side, e.g. fsGroup on Kubernetes).
RUN mkdir -p /etc/headscale /var/lib/headscale /var/run/headscale \
 && chown -R 65532:65532 /etc/headscale /var/lib/headscale /var/run/headscale \
 && chmod 770 /var/run/headscale \
 && chmod 755 /entrypoint.sh

USER 65532:65532

ENTRYPOINT ["/entrypoint.sh"]
CMD ["serve"]
