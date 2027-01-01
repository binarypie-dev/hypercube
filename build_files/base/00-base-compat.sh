#!/bin/bash
# Differences between BlueBuild's fedora-base and uBlue's retired base-main
#
# fedora-base is modelled on base-main and has nearly the same packages. This
# adds the uBlue helpers Hypercube uses and restores base-main's update
# behaviour. (uBlue's akmods repo and Secure Boot key are added by
# 00-kernel-akmods.sh.) Runs before the other scripts in this directory.

set -eoux pipefail

# ujust and its recipes (imported by /usr/share/ublue-os/justfile), TPM2 LUKS
# unlock helpers, and the staged-update timers
dnf5 -y copr enable ublue-os/packages
dnf5 -y install ublue-os-just ublue-os-luks ublue-os-update-services
# ublue-os-just ships its own justfile; build.sh already copied Hypercube's, so
# put it back
install -m644 /ctx/system_files/shared/usr/share/ublue-os/justfile /usr/share/ublue-os/justfile

# fedora-base enables bootc-fetch-apply-updates, which reboots the machine by
# itself once an update is downloaded. Use uBlue's setup instead: updates are
# staged in the background and apply at the next reboot.
systemctl disable bootc-fetch-apply-updates.timer
systemctl unmask rpm-ostreed-automatic.timer
install -Dm644 /usr/share/ublue-os/update-services/etc/rpm-ostreed.conf /etc/rpm-ostreed.conf
systemctl enable rpm-ostreed-automatic.timer

# Same job as the flatpak-*-update timers from ublue-os-update-services
systemctl disable flatpak-system-updates.timer
systemctl --global disable flatpak-user-updates.timer
systemctl enable flatpak-system-update.timer
systemctl --global enable flatpak-user-update.timer

echo "Base compatibility setup complete"
