FROM --platform=$TARGETPLATFORM docker.io/ubuntu:rolling@sha256:29ac5e68db830ab61b7d77c1ffdb78c73f0631de88a5d77bf4399868f64f38dd

ARG TARGETPLATFORM
ARG BUILDPLATFORM
ARG VERSION
ARG CHANNEL
ARG TARGETARCH

# The base image used to be ghcr.io/onedr0p/ubuntu, which shipped a `kah`
# user/group (uid/gid 568) and created /app. The current base is plain
# ubuntu:rolling, so create `kah` here (same uid/gid) before it is referenced
# by chown and by the Apache entrypoint (APACHE_RUN_USER/GROUP), and create
# /app as Apache's runtime/log directory.
RUN apt update \
    && apt-get install -y apache2 ssl-cert libapache2-mod-musicindex \
    && apt-get -y clean all \
    && groupadd --system --gid 568 kah \
    && useradd --system --uid 568 --gid 568 --no-create-home kah \
    && mkdir -p /music /cache /app \
    && chown -R kah:kah /music /cache /app \
    && a2enmod ssl musicindex \
    && a2ensite default-ssl \
    && rm -rf /var/www/html \
    && ln -s /music /var/www/html

COPY ./apps/apache-musicindex/config/musicindex.conf /etc/apache2/conf-enabled/
COPY ./apps/apache-musicindex/entrypoint.sh /entrypoint.sh

WORKDIR /music

EXPOSE 80 443

CMD ["/entrypoint.sh"]
