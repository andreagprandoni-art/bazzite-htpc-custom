#!/usr/bin/env bash
set -euxo pipefail

# Ensure /root target directory exists
mkdir -p "$(realpath /root)"

# Clear versionlocks if any to avoid dnf conflicts in live packages
dnf5 -y versionlock clear || true

# Install live-boot, Anaconda installer, and EFI CD boot tools
dnf5 -y install \
  dracut-live \
  livesys-scripts \
  anaconda-live \
  libblockdev-btrfs \
  libblockdev-lvm \
  libblockdev-dm \
  grub2-efi-x64-cdboot \
  xorriso \
  isomd5sum

# Regenerate initramfs with live squashfs support
kernel=$(kernel-install list --json pretty | jq -r '.[] | select(.has_kernel == true) | .version' | head -n1)
DRACUT_NO_XATTR=1 dracut -v --force --zstd --reproducible --no-hostonly \
  --add "dmsquash-live dmsquash-live-autooverlay" \
  "/usr/lib/modules/${kernel}/initramfs.img" "${kernel}"

# Configure KDE live session (do not autostart Steam inside Live ISO)
sed -i "s/^livesys_session=.*/livesys_session=kde/" /etc/sysconfig/livesys
systemctl enable livesys.service livesys-late.service
rm -vf /etc/skel/.config/autostart/steam*.desktop || true

# Needed for Anaconda Web UI
mkdir -p /var/lib/rpm-state

# Anaconda profile for Bazzite
mkdir -p /etc/anaconda/profile.d
cat >/etc/anaconda/profile.d/bazzite.conf <<'EOF'
[Profile]
profile_id = bazzite

[Profile Detection]
os_id = bazzite

[Network]
default_on_boot = FIRST_WIRED_WITH_LINK

[Bootloader]
efi_dir = fedora
menu_auto_hide = True

[Storage]
default_scheme = BTRFS
btrfs_compression = zstd:1

[Localization]
use_geolocation = False
EOF

# Point Anaconda interactive installer to our custom GHCR image
cat >/usr/share/anaconda/interactive-defaults.ks <<'EOF'
ostreecontainer --url=ghcr.io/andreagprandoni-art/bazzite-htpc-custom:latest --transport=registry --no-signature-verification
EOF

# Provide EFI tree where Titanoboa expects it
mkdir -p /boot/efi
cp -av /usr/lib/efi/*/*/EFI /boot/efi/
cp -v /boot/efi/EFI/fedora/grubx64.efi /boot/efi/EFI/BOOT/fbx64.efi || true

# Larger /var/tmp tmpfs in live environment for ostree/bootc
mkdir -p /var/tmp
cat >/etc/systemd/system/var-tmp.mount <<'EOF'
[Unit]
Description=Larger tmpfs for /var/tmp on live system

[Mount]
What=tmpfs
Where=/var/tmp
Type=tmpfs
Options=size=50%%,nr_inodes=1m,x-systemd.graceful-option=usrquota

[Install]
WantedBy=local-fs.target
EOF
systemctl enable var-tmp.mount

# Titanoboa ISO metadata
mkdir -p /usr/lib/bootc-image-builder
cp /src/iso.yaml /usr/lib/bootc-image-builder/iso.yaml

dnf5 clean all
