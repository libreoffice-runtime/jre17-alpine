# libreoffice-runtime

Open-source **LibreOffice Writer + Eclipse Temurin 17 (Alpine)** container base for headless document → PDF conversion.

```dockerfile
FROM ghcr.io/libreoffice-runtime/jre17-alpine:25.8
COPY app.jar /app/app.jar
USER appuser
ENTRYPOINT ["/sbin/tini", "-s", "--"]
CMD ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
```

## Image

| Item | Value |
|------|--------|
| Registry | `ghcr.io/libreoffice-runtime/jre17-alpine` |
| Base | `eclipse-temurin:17.0.19_10-jre-alpine-3.23` (digest-pinned) |
| LibreOffice | Alpine `libreoffice-writer` **25.8.1.1-r5** |
| User | `appuser` (uid 1000) |
| Init | `tini` (reaps `soffice` children) |

Includes Noto Ethiopic fonts and a fontconfig preference for Amharic-friendly defaults. Optional OFL fonts may live under `fonts/custom/` — see [fonts/README.md](fonts/README.md).

## Build locally

```bash
docker build -t ghcr.io/libreoffice-runtime/jre17-alpine:local .
docker run --rm ghcr.io/libreoffice-runtime/jre17-alpine:local
# → LibreOffice version line
```

## Consume from an app

1. Keep your multi-stage **build** stage as-is (JDK + Gradle).
2. Replace the fat runtime stage with `FROM ghcr.io/libreoffice-runtime/jre17-alpine:<tag>@sha256:…`.
3. Copy the JAR, set `JAVA_OPTS`, healthcheck, and `CMD` in the app Dockerfile.
4. Pin by **digest** in production.

## CVE / apk pins

OS packages are version-pinned in the `Dockerfile` so Trivy and `apk` stay reproducible. When Alpine publishes fixes, bump pins here and cut a new image tag; app repos only rebase.

## License

- This repository’s Dockerfiles and scripts: [Apache-2.0](LICENSE)
- LibreOffice: MPL-2.0 (and related) — see upstream
- Noto fonts: SIL Open Font License
