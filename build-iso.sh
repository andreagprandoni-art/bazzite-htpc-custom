#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "Errore: questo script va eseguito su un sistema Linux x86_64 (host attuale: $(uname -m))."
  echo "Puoi invece usare il workflow GitHub Actions incluso in .github/workflows/build.yml."
  exit 1
fi

IMAGE_TAG="localhost/bazzite-htpc-custom:latest"

echo "=== 1/2 Build OCI image ($IMAGE_TAG) ==="
sudo podman build -t "$IMAGE_TAG" -f Containerfile .

echo "=== 2/2 Generate Anaconda ISO in ./output ==="
mkdir -p output
sudo podman run \
  --rm \
  --privileged \
  --pull=newer \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  -v "$(pwd)/disk_config/iso.toml:/config.toml:ro" \
  -v "$(pwd)/output:/output" \
  quay.io/centos-bootc/bootc-image-builder:latest \
  --type anaconda-iso \
  --config /config.toml \
  "$IMAGE_TAG"

echo "Fatto! Trovi la ISO in: $(pwd)/output/bootiso/install.iso"
