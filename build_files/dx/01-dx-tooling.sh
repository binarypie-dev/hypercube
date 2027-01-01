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
dnf5 -y install cosign

### TUI Developer Tools - From Hypercube COPR
dnf5 -y install \
    lazyjournal \
    lazysql \
    resterm

### Enable libvirtd for VM management
systemctl enable libvirtd.service

echo "DX tooling installed successfully"
