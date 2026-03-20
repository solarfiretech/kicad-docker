FROM ubuntu:24.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '%s\n' \
      'Acquire::Retries "6";' \
      'Acquire::ForceIPv4 "true";' \
      'Acquire::http::Timeout "60";' \
      'Acquire::https::Timeout "60";' \
      > /etc/apt/apt.conf.d/80-retry-network.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      software-properties-common \
      ca-certificates \
      gnupg \
      dbus-x11 \
      libgl1 \
      libgl1-mesa-dri \
      libglx-mesa0 \
      mesa-utils; \
    add-apt-repository --yes ppa:kicad/kicad-9.0-releases; \
    apt-get update; \
    n=0; \
    until [ "$n" -ge 3 ]; do \
      apt-get install -y --install-recommends --fix-missing kicad && break; \
      n=$((n + 1)); \
      echo "KiCad install attempt $n failed; refreshing apt metadata and retrying..."; \
      apt-get update; \
      sleep 15; \
    done; \
    [ "$n" -lt 3 ]; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /projects

ENTRYPOINT ["kicad"]