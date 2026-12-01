ARG TARGETPLATFORM
ARG BUILDPLATFORM
ARG CHANNEL
ARG TARGETARCH
ARG VERSION

FROM --platform=$TARGETPLATFORM ghcr.io/angelnu/debian-novnc:13.8@sha256:cdf182ed767b5abe05290fef8ab95f90e022f04653db4e44c1e6b47bb881e72a
ARG VERSION
# Resolved by the build workflow (where the automatic Actions token is
# available) and passed in as a build argument: see
# apps/freecad-novnc/ci/download-url.sh. Keeping it out of the image build
# avoids unauthenticated (rate limited) calls to api.github.com and keeps the
# token from being written into an image layer.
ARG DOWNLOAD_URL
ARG APP_UID=33
ARG APP_GID=33

RUN apt-get update -y && \
    apt-get install -y --no-install-recommends curl jq openssh-client rsync ca-certificates tar xzip gzip bzip2 zip unzip locales locales-all \
            libglu1-mesa libgtk-3-0 libegl1 libpci3 && \
    rm -rf /var/lib/apt/lists

# The Download directory is set for Firefox and other browsers and /prints/ is
# added to the file explorer bookmarks for easy access.
#
# If no URL was passed in, it is resolved without using api.github.com (rate
# limited for unauthenticated calls): the tag is taken from the redirect of
# /releases/latest and the asset from the release page.
RUN set -eux; \
    url="${DOWNLOAD_URL:-}"; \
    if [ -z "${url}" ]; then \
        tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/FreeCAD/FreeCAD/releases/latest)"; \
        tag="${tag##*/tag/}"; \
        asset="$(curl -fsSL "https://github.com/FreeCAD/FreeCAD/releases/expanded_assets/${tag}" \
            | grep -o -E 'href="[^"]*Linux-x86_64[^"]*\.AppImage"' | head -n 1 \
            | sed -e 's/^href="//' -e 's/"$//')"; \
        if [ -z "${asset}" ]; then \
            echo "ERROR: could not resolve the FreeCAD AppImage download URL (tag: ${tag})" >&2; \
            exit 1; \
        fi; \
        url="https://github.com${asset}"; \
    fi; \
    mkdir -p /app/; \
    curl -fsSL "${url}" > /app/freecad.appimage; \
    chmod 755 /app/freecad.appimage; \
    cd /app; \
    ./freecad.appimage --appimage-extract; \
    rm freecad.appimage; \
    deluser www-data; \
    groupadd --gid $APP_UID app; \
    useradd -g app --uid $APP_GID --create-home --home-dir /home/app --shell /bin/bash app; \
    mkdir -p /configs; \
    mkdir -p /prints/; \
    locale-gen en_US; \
    mkdir /configs/.local; \
    mkdir -p /configs/.config/; \
    ln -s /configs/.config/ /home/app/; \
    echo "XDG_DOWNLOAD_DIR=\"/prints/\"" >> /home/app/.config/user-dirs.dirs; \
    echo "file:///prints prints" >> /home/app/.gtk-bookmarks; \
    chown -R 33:33 /app/ /home/app/ /prints/ /configs/

COPY ./apps/freecad-novnc/config/*.conf /etc/supervisord.d/
