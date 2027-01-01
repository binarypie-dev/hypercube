#!/bin/bash
# Hypercube DX (Developer Experience) Tooling
# Installs Distrobox, container tools, and dev utilities

set -ouex pipefail

echo "Installing DX tooling..."

### Distrobox - Container-based dev environments
dnf5 -y install distrobox

### Container tools (Podman is in the base image, add full stack)
dnf5 -y install \
    podman \
    podman-compose \
    podman-docker \
    podman-tui \
    buildah \
    skopeo

### Additional dev utilities
dnf5 -y install \
    just \
    direnv \
    openssl \
    openssh-clients \
    rsync \
    wget \
    curl \
    unzip \
    zip \
    tar \
    qemu-img

### VM management tools
dnf5 -y install \
    libvirt \
    virt-install \
    virt-manager \
    virt-viewer

### Linting
# (shfmt was dropped: it's orphaned in Fedora 45 and nothing in the image uses
# it. Contributors running `just format` can install it themselves.)
dnf5 -y install ShellCheck

### Container signing
# Not in Fedora's repos; uBlue's base images shipped Sigstore's own RPM
COSIGN_VERSION="3.1.7"
COSIGN_SHA256="8165d643c96301b28e9afc93ef1d4f5c700dfae2ff82b397c913c9ce64a5f801"
curl -fsSL --retry 3 -o /tmp/cosign.rpm \
    "https://github.com/sigstore/cosign/releases/download/v${COSIGN_VERSION}/cosign-${COSIGN_VERSION}-1.x86_64.rpm"
echo "${COSIGN_SHA256}  /tmp/cosign.rpm" | sha256sum --check
dnf5 -y install --no-gpgchecks /tmp/cosign.rpm
rm -f /tmp/cosign.rpm

### TUI Developer Tools - From Hypercube COPR
dnf5 -y install \
    lazyjournal \
    lazysql \
    resterm

### Enable libvirtd for VM management
systemctl enable libvirtd.service

echo "DX tooling installed successfully"
