ARG DEBIAN_VERSION=13-slim
ARG MERYL_VERSION=1.4.2
ARG MERYL_SHA256=01a9994d72d2610fee01966ccd554592a877f554ea0804fd0c64fb8a533fc825

# builder #####################################################################

FROM debian:${DEBIAN_VERSION} AS builder

ARG MERYL_VERSION
ARG MERYL_SHA256
ARG MERYL_URL="https://github.com/marbl/meryl/releases/download/v${MERYL_VERSION}/meryl-${MERYL_VERSION}.tar.xz"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        libbz2-dev \
        libcurl4-openssl-dev \
        liblzma-dev \
        libssl-dev \
        perl \
        pkg-config \
        xz-utils \
        zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/build

# The release source bundle includes Meryl's utility code and bundled HTSlib.
RUN curl -fsSL --retry 3 -o meryl.tar.xz "${MERYL_URL}" \
    && echo "${MERYL_SHA256}  meryl.tar.xz" | sha256sum -c - \
    && tar -xJf meryl.tar.xz \
    && make -C "meryl-${MERYL_VERSION}/src" -j"$(nproc)" \
        BUILDOPTIMIZED=1 TARGET_DIR=/opt/meryl \
    && install -Dm644 "meryl-${MERYL_VERSION}/README.licenses" /opt/meryl/share/doc/meryl/README.licenses

# runtime #####################################################################

FROM debian:${DEBIAN_VERSION} AS runtime

ARG DEBIAN_VERSION
ARG MERYL_VERSION

LABEL org.opencontainers.image.title="meryl" \
    org.opencontainers.image.description="Meryl k-mer counter on debian:${DEBIAN_VERSION}" \
    org.opencontainers.image.version="${MERYL_VERSION}" \
    org.opencontainers.image.source="https://github.com/marbl/meryl"

ENV DEBIAN_FRONTEND=noninteractive \
    PATH=/opt/meryl/bin:${PATH} \
    LC_ALL=C.UTF-8

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        gzip \
        libbz2-1.0 \
        libcurl4t64 \
        libgomp1 \
        liblzma5 \
        libssl3t64 \
        libstdc++6 \
        procps \
        zlib1g \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY --from=builder /opt/meryl/bin /opt/meryl/bin
COPY --from=builder /opt/meryl/share /opt/meryl/share

RUN meryl --version

CMD ["meryl", "--version"]
