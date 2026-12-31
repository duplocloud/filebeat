# duplocloud/opensearch:2.8.0-r2 (default) and duplocloud/opensearch:2.11.0-r2
# Diagnostics hosts run OpenSearch 2.8.0 with Temurin 17.0.7, or 2.11.0 with Temurin 17.0.8.
# CVE-2026-114938 is fixed in Temurin 17.0.21.1+2. The 17.0.21 build without the .1 is still vulnerable.
# Build 2.8.0-r2 with no extra args. Build 2.11.0-r2 with --build-arg OPENSEARCH_VERSION=2.11.0.

ARG OPENSEARCH_VERSION=2.8.0

FROM amazonlinux:2 AS temurin

# BuildKit sets TARGETARCH. An amd64 default installs the x64 JDK in an arm64 image.
ARG TARGETARCH
ARG TEMURIN_VERSION=17.0.21.1
ARG TEMURIN_BUILD=2

RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) arch=x64; sha=0b0ac5eab6db6abaec68c9913bcddb31321e5da411c45073d520d9c125e6f7b4 ;; \
      arm64) arch=aarch64; sha=1d808f4b558e9de63d8ba3ead21ffc8b9de204894eff3c19d52c1480aa17cc58 ;; \
      *) echo "unsupported architecture ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    yum install -y curl tar gzip; \
    base="https://github.com/adoptium/temurin17-binaries/releases/download"; \
    ver="jdk-${TEMURIN_VERSION}%2B${TEMURIN_BUILD}"; \
    file="OpenJDK17U-jdk_${arch}_linux_hotspot_${TEMURIN_VERSION}_${TEMURIN_BUILD}.tar.gz"; \
    curl -fsSL -o /tmp/temurin.tar.gz "${base}/${ver}/${file}"; \
    echo "${sha}  /tmp/temurin.tar.gz" | sha256sum -c -; \
    mkdir -p /opt/jdk; \
    tar -xzf /tmp/temurin.tar.gz -C /opt/jdk --strip-components=1; \
    rm -f /tmp/temurin.tar.gz

FROM opensearchproject/opensearch:${OPENSEARCH_VERSION}

USER root
RUN rm -rf /usr/share/opensearch/jdk
COPY --from=temurin --chown=1000:1000 /opt/jdk /usr/share/opensearch/jdk
RUN set -o pipefail; /usr/share/opensearch/jdk/bin/java -version 2>&1 | grep -F '17.0.21.1'

USER 1000
RUN /usr/share/opensearch/bin/opensearch-plugin install --batch repository-s3
