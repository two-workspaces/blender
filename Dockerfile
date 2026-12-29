FROM linuxserver/blender:5.3.1-ls253

# Fail the build if a security update has not reached the mirror.
ARG PASSWD_MIN=1:4.17.4-2ubuntu3.2
ARG SUDO_MIN=1.9.17p2-1ubuntu3.4
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade passwd login.defs sudo \
 && rm -rf /var/lib/apt/lists/* \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' passwd)" ge "$PASSWD_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' sudo)" ge "$SUDO_MIN"

# MAX_RES capped the Xvfb screen on older X11 bases. This base streams a
# Wayland desktop, which ignores it (a 4K window became 4800x2700); on small
# plans 15-small-plan-resolution locks the size instead. Kept for X11 fallback.
ENV MAX_RES=3840x2160

# The Selkies 2.3 base has no nginx: Selkies serves the desktop itself, asking for
# CUSTOM_USER / PASSWORD (basic auth) on everything but its own GET /api/health. It listens on
# loopback :3002 here, behind railway-proxy on Railway's port, which relays it untouched and keeps
# answering /healthcheck, the path the template and services deployed from this repo probe.
ENV CUSTOM_PORT=3002 SELKIES_ADDR=127.0.0.1
COPY root/ /
RUN chmod +x /custom-cont-init.d/15-small-plan-resolution /custom-services.d/drop-file-cache /custom-services.d/railway-proxy /usr/local/bin/drop-file-cache /usr/local/bin/railway-proxy /usr/local/bin/blender \
 && ln -sf /usr/local/bin/blender /usr/bin/blender
