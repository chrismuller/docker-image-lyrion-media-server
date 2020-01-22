#!/bin/sh

# SPDX-FileCopyrightText: 2020 Mark Jonas <toertel@gmail.com>
#
# SPDX-License-Identifier: MIT

# Exit immediately if a command exits with a non-zero status
set -e

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 REGISTRY_USER REGISTRY_REPO ARCHITECTURE" >&2
  exit 1
fi

CONTAINER_REGISTRY_USER="$1"
CONTAINER_REGISTRY_REPO="$2"
CONTAINER_ARCH="$3"

case ${CONTAINER_ARCH} in
  amd64       ) qemu_arch="x86_64" ;;
  arm32v[5-7] ) qemu_arch="arm" ;;
  arm64v8     ) qemu_arch="aarch64" ;;
  *           )
    echo ERROR: Unsupported architecture \'"${CONTAINER_ARCH}"\'
    exit 1
esac

# Instantiate templates and fill in variables
cp Dockerfile.template "Dockerfile.${CONTAINER_ARCH}"
sed -i "s/__BASEIMAGE_ARCH__/${CONTAINER_ARCH}/g" "Dockerfile.${CONTAINER_ARCH}"
sed -i "s/__QEMU_ARCH__/${qemu_arch}/g" "Dockerfile.${CONTAINER_ARCH}"

if [ "${CONTAINER_ARCH}" = 'amd64' ]; then
  # Remove __CROSS_ commands for amd64 (native) builds
  sed -i "/__CROSS_/d" "Dockerfile.${CONTAINER_ARCH}"
else
  # Activate __CROSS_ commands for cross builds
  sed -i "s/__CROSS_//g" "Dockerfile.${CONTAINER_ARCH}"
fi

container_tag="${CONTAINER_REGISTRY_USER}/${CONTAINER_REGISTRY_REPO}:${CONTAINER_ARCH}-latest"
echo "+++ Build ${container_tag}"
docker build -f "Dockerfile.${CONTAINER_ARCH}" -t "${container_tag}" .
