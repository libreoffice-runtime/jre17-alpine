# LibreOffice + Temurin JRE runtime base (Alpine).
# Intended as: FROM ghcr.io/libreoffice-runtime/jre17-alpine:<tag>
#
# Pin both the JRE and Alpine release so apk version pins resolve against a
# consistent repository. Bump tags deliberately when upgrading LO / Java / OS.
FROM eclipse-temurin:17.0.19_10-jre-alpine-3.23@sha256:b0ae54a36f82e04dc6c45e40ca5c55762e20b9a0858ee457faf557d440a9b571

# gcompat: glibc compatibility for native libs (e.g. Snappy via kafka-clients).
# LibreOffice Writer + Noto Ethiopic for document → PDF conversion with Amharic.
RUN apk add --no-cache \
    gcompat=1.1.0-r4 \
    tzdata=2026f-r0 \
    tini \
    libreoffice-common=25.8.1.1-r5 \
    libreoffice-writer=25.8.1.1-r5 \
    libreoffice-lang-en_us=25.8.1.1-r5 \
    wget=1.25.0-r2 \
    fontconfig=2.17.1-r0 \
    font-dejavu=2.37-r6 \
    ttf-liberation=2.1.5-r2 \
    font-noto=2026.11.01-r0 \
    font-noto-ethiopic=2026.11.01-r0 \
    brotli-libs=1.2.1-r0 \
    openssl=3.5.10-r0 \
    libcrypto3=3.5.10-r0 \
    libssl3=3.5.10-r0 \
    busybox=1.37.0-r34 \
    busybox-binsh=1.37.0-r34 \
    ssl_client=1.37.0-r34 \
    cups-libs=2.4.21-r0 \
    libfontenc=1.1.10-r0 \
    musl=1.2.5-r24 \
    musl-utils=1.2.5-r24 \
    p11-kit=0.26.2-r0 \
    p11-kit-trust=0.26.2-r0 \
    sqlite-libs=3.54.1-r1 \
    zlib=1.4-r0 \
    dbus-libs=1.16.6-r0 \
    && fc-cache -fv

# Prefer Noto Ethiopic for serif/sans when Amharic (and related) text is present.
COPY fonts/conf.d/99-ethiopic-fonts.conf /etc/fonts/conf.d/99-ethiopic-fonts.conf

# Optional OFL/custom fonts (see fonts/README.md). Empty glob is fine.
RUN mkdir -p /usr/share/fonts/custom
COPY fonts/custom/ /usr/share/fonts/custom/
RUN find /usr/share/fonts/custom -type f \( -name '*.ttf' -o -name '*.otf' \) -exec chmod 644 {} + \
    && fc-cache -fv

ENV TZ=UTC \
    HOME=/home/appuser \
    XDG_CACHE_HOME=/home/appuser/.cache \
    LIBREOFFICE_PATH=/usr/lib/libreoffice

RUN addgroup -g 1000 -S appgroup \
    && adduser -u 1000 -S appuser -G appgroup \
    && mkdir -p /templates /app/template-cache \
        /home/appuser/.cache/fontconfig \
        /var/cache/fontconfig \
        /tmp/libreoffice-home \
    && chown -R appuser:appgroup /templates /app /home/appuser \
        /var/cache/fontconfig /tmp/libreoffice-home

WORKDIR /app
USER appuser

# Consumers should override CMD. tini reaps LibreOffice child processes.
ENTRYPOINT ["/sbin/tini", "-s", "--"]
CMD ["soffice", "--version"]
