# Build the Sky-Arc theme (darker variant, GTK 3/4 + Plank) in an isolated
# environment, so no build tools need to be installed on the host.
#
# Usage:
#   docker build -t sky-arc-theme .
#   id=$(docker create sky-arc-theme) && docker cp "$id:/usr/share/themes" ./dist && docker rm "$id"
#
# The final image contains only the installed theme tree (prefix /usr).

FROM debian:bookworm-slim AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        meson \
        ninja-build \
        sassc \
        libglib2.0-dev-bin \
        python3 \
        inkscape \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .

# Build and install into an isolated staging root.
RUN meson setup --prefix=/usr -Dvariants=darker -Dthemes=gtk3,gtk4,plank build/ \
    && meson install -C build/ --destdir /out

FROM scratch

COPY --from=build /out /

LABEL org.opencontainers.image.title="Sky-Arc-Darker theme" \
      org.opencontainers.image.description="Compiled Sky-Arc theme (darker variant, GTK 3/4, Plank)"
