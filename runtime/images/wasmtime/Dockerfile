# wasmtime, the WebAssembly component runtime the machine driver runs in a container, RFC vr5lw.
ARG WASMTIME_VERSION=51.0.1
ARG WASMTIME_SHA256_AMD64=8c811009ab8a6eb455848db88de26b4f907fda6369327eb8f836e2c1c05f48f8
ARG WASMTIME_SHA256_ARM64=84646ecd42823fb3cbec4479d0c0c629f0e99bf441a73e3bbee0366658ca729a

FROM --platform=$BUILDPLATFORM busybox:1.37.0-glibc@sha256:555de78fa64c3a15fd442992286d06d568b3a7d704fb8c9bf628b435d529d2a2 AS fetch-amd64
ARG WASMTIME_VERSION
ARG WASMTIME_SHA256_AMD64
ADD --checksum=sha256:${WASMTIME_SHA256_AMD64} https://github.com/bytecodealliance/wasmtime/releases/download/v${WASMTIME_VERSION}/wasmtime-v${WASMTIME_VERSION}-x86_64-linux.tar.xz /wasmtime.tar.xz

FROM --platform=$BUILDPLATFORM busybox:1.37.0-glibc@sha256:555de78fa64c3a15fd442992286d06d568b3a7d704fb8c9bf628b435d529d2a2 AS fetch-arm64
ARG WASMTIME_VERSION
ARG WASMTIME_SHA256_ARM64
ADD --checksum=sha256:${WASMTIME_SHA256_ARM64} https://github.com/bytecodealliance/wasmtime/releases/download/v${WASMTIME_VERSION}/wasmtime-v${WASMTIME_VERSION}-aarch64-linux.tar.xz /wasmtime.tar.xz

FROM fetch-${TARGETARCH} AS fetch
RUN mkdir /out && tar -xJf /wasmtime.tar.xz -C /out && mv /out/*/wasmtime /wasmtime

FROM gcr.io/distroless/cc-debian13:nonroot@sha256:147226966a55b5d45e282d5c504872f2b0abcc2ef2a3a7eba44f8e175f872bdd
ARG WASMTIME_VERSION
LABEL org.opencontainers.image.version=${WASMTIME_VERSION}
COPY --from=fetch --chmod=0755 /wasmtime /usr/local/bin/wasmtime
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/wasmtime"]
