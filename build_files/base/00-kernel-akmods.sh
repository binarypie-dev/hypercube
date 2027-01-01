#!/bin/bash
# Hypercube Kernel, Kernel Modules & NVIDIA Driver
# Based on Bluefin's approach: https://github.com/ublue-os/bluefin/blob/main/build_files/base/03-install-kernel-akmods.sh
#
# A kernel module only loads on the exact kernel it was built for, so the
# kernel, the hardware kmods and the NVIDIA driver all come from one matching
# pair of uBlue images:
#   akmods-nvidia-open:<flavor>-<fedora>           kernel RPMs, kmod-nvidia, driver
#   akmods:<flavor>-<fedora>-<that exact kernel>   xone, openrazer, v4l2loopback
# Bazzite, Bluefin and Aurora do the same. The kernel shipped in the base image
# is always replaced, even at the same version: the base's is signed with
# BlueBuild's key, uBlue's with the key Hypercube users have enrolled for
# Secure Boot. Letting dnf pick a newer kernel to satisfy a kmod is what used to
# swap the prebuilt NVIDIA module for an empty akmod stub.

set -eoux pipefail

echo "Installing kernel, kernel modules and NVIDIA driver..."

FEDORA_VERSION="$(rpm -E %fedora)"
AKMODS_FLAVOR="${AKMODS_FLAVOR:-main}"

# Download a single-layer akmods image and unpack it into a directory
fetch_akmods() {
  local image="$1" dest="$2" layer
  skopeo copy --retry-times 3 "docker://ghcr.io/ublue-os/${image}" "dir:${dest}.oci"
  mkdir -p "${dest}"
  for layer in $(jq -r '.layers[].digest' <"${dest}.oci/manifest.json" | cut -d : -f 2); do
    tar -xzf "${dest}.oci/${layer}" -C "${dest}"
  done
  rm -rf "${dest}.oci"
}

NVIDIA_DIR=/tmp/akmods-nvidia
AKMODS_DIR=/tmp/akmods
fetch_akmods "akmods-nvidia-open:${AKMODS_FLAVOR}-${FEDORA_VERSION}" "${NVIDIA_DIR}"

# Sets KERNEL_VERSION (the kernel kmod-nvidia was built for)
# shellcheck source=/dev/null
source "${NVIDIA_DIR}/rpms/kmods/nvidia-vars"
echo "Using kernel: ${KERNEL_VERSION}"
fetch_akmods "akmods:${AKMODS_FLAVOR}-${FEDORA_VERSION}-${KERNEL_VERSION}" "${AKMODS_DIR}"

### Base packages ###
# The base image can lag behind Fedora's repos. Installing on top of old
# packages breaks as they drift apart: 32-bit Mesa conflicts with an older
# 64-bit one, and the zstd CLI that dracut runs refuses a newer libzstd. Bring
# everything up to date first, which also picks up security fixes. The kernel
# is handled separately below.
dnf5 -y upgrade --refresh --exclude='kernel*'

### Kernel ###
OLD_KERNEL="$(rpm -q kernel-core --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}')"
for pkg in kernel kernel-core kernel-modules kernel-modules-core kernel-modules-extra; do
  if rpm -q "${pkg}" &>/dev/null; then
    rpm --erase --nodeps "${pkg}"
  fi
done
# Generated files (initramfs, depmod output) aren't owned by the packages, and
# bootc allows only one kernel directory
rm -rf "/usr/lib/modules/${OLD_KERNEL}"
dnf5 -y install "${NVIDIA_DIR}"/kernel-rpms/kernel-{"${KERNEL_VERSION}","core-${KERNEL_VERSION}","modules-${KERNEL_VERSION}","modules-core-${KERNEL_VERSION}","modules-extra-${KERNEL_VERSION}"}.rpm
# Nothing installed later may replace the kernel the modules were built for
dnf5 versionlock add kernel kernel-core kernel-modules kernel-modules-core kernel-modules-extra

# uBlue's akmods COPR (common kmod dependencies) and Secure Boot signing key
dnf5 -y install "${AKMODS_DIR}"/rpms/ublue-os/ublue-os-akmods-addons-*.rpm
sed -i 's@enabled=0@enabled=1@g' /etc/yum.repos.d/_copr_ublue-os-akmods.repo

# Install hardware support kmods (xone, openrazer, framework-laptop,
# v4l2loopback) together with their -kmod-common packages from common/.
# Not every kmod exists for every Fedora release (framework-laptop is gone
# from the 45 akmods image), so each one is installed on its own: a missing
# kmod must not take the others down with it.
shopt -s nullglob
for kmod in xone openrazer framework-laptop v4l2loopback; do
  kmod_rpms=("${AKMODS_DIR}"/rpms/kmods/kmod-"${kmod}"-*.rpm)
  if [[ ${#kmod_rpms[@]} -eq 0 ]]; then
    echo "WARNING: no ${kmod} kmod in akmods:${AKMODS_FLAVOR}-${FEDORA_VERSION}, skipping"
    continue
  fi
  rpms=("${kmod_rpms[@]}" "${AKMODS_DIR}"/rpms/common/"${kmod}"*.rpm)
  echo "Installing ${kmod} kmod..."
  dnf5 -y install "${rpms[@]}" || echo "WARNING: Failed to install ${kmod} kmod"
done
shopt -u nullglob

### NVIDIA driver ###
# Fedora's own container toolkit conflicts with NVIDIA's
dnf5 config-manager setopt excludepkgs=golang-github-nvidia-container-toolkit
# uBlue's installer, shipped in the akmods image: driver (incl. 32-bit libs for
# Steam), container toolkit and the matching prebuilt kmod
AKMODNV_PATH="${NVIDIA_DIR}/rpms" "${NVIDIA_DIR}/rpms/ublue-os/nvidia-install.sh"
# Keep the driver at the version of the kernel module
mapfile -t nvidia_pkgs < <(rpm -qp --queryformat '%{NAME}\n' "${NVIDIA_DIR}"/rpms/nvidia/*.rpm | sort -u)
dnf5 versionlock add kmod-nvidia "${nvidia_pkgs[@]}"

# Post-install nvidia configuration
rm -f /usr/share/vulkan/icd.d/nouveau_icd.*.json
ln -sf libnvidia-ml.so.1 /usr/lib64/libnvidia-ml.so

# nvidia-settings ships an XDG autostart entry that runs
# `nvidia-settings --load-config-only`. That needs an X server driven by the
# NVIDIA driver, so under a Wayland session it always fails (and session
# managers that turn XDG autostart entries into systemd user units report it
# as a failed app-nvidia\x2dsettings\x2dload@autostart.service). Drop it.
rm -f /etc/xdg/autostart/nvidia-settings-load.desktop

# Configure kernel arguments for NVIDIA (the driver packages don't set any)
mkdir -p /usr/lib/bootc/kargs.d/
cat >/usr/lib/bootc/kargs.d/00-nvidia.toml <<'EOF'
kargs = ["rd.driver.blacklist=nouveau", "modprobe.blacklist=nouveau", "nvidia-drm.modeset=1", "initcall_blacklist=simpledrm_platform_driver_init"]
EOF

# systemd-gpt-auto-generator wants to automount the EFI partition at /efi, which
# doesn't exist on an ostree root, so the unit fails on every boot. Nothing here
# uses it; bootupd mounts the partition itself when it updates the bootloader.
systemctl mask efi.automount

# Cleanup
rm -rf "${AKMODS_DIR}" "${NVIDIA_DIR}"

echo "Kernel modules and NVIDIA configuration installed for kernel ${KERNEL_VERSION}"
