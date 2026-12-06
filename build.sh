#!/usr/bin/env bash
set -euo pipefail

# TurulOS Live ISO build script (Debian 13 Trixie, amd64)
# Futtatás Debian / Ubuntu Linuxon rootként (sudo ./build.sh)

if [[ $EUID -ne 0 ]]; then
  echo "Hiba: Root jogosultság szükséges (sudo ./build.sh)" >&2
  exit 1
fi

ARCH="amd64"
DISTRO="trixie"
ISO_NAME="TurulOS-${DISTRO}-${ARCH}.iso"

echo "==> Előző build takarítása..."
lb clean --purge || true

echo "==> live-build konfigurálása (${DISTRO} / ${ARCH})..."
lb config \
  --mode debian \
  --distribution "${DISTRO}" \
  --architectures "${ARCH}" \
  --archive-areas "main contrib non-free non-free-firmware" \
  --backports true \
  --compression xz \
  --binary-images iso-hybrid \
  --bootappend-live "boot=live components locales=hu_HU.UTF-8 keyboard-layouts=hu noautologin quiet splash" \
  --debian-installer none \
  --iso-application "TurulOS Live" \
  --iso-publisher "TurulOS" \
  --iso-volume "TURULOS_LIVE" \
  --memtest none \
  --apt-recommends true \
  --linux-flavours amd64

echo "==> Jogosultságok beállítása a hookokhoz és szkriptekhez..."
chmod +x config/hooks/live/*.hook.* 2>/dev/null || true
chmod +x config/includes.chroot/usr/local/bin/* 2>/dev/null || true

echo "==> ISO build indítása..."
lb build

if [[ -f "live-image-${ARCH}.hybrid.iso" ]]; then
  mv "live-image-${ARCH}.hybrid.iso" "${ISO_NAME}"
  echo "==> Kész: ${ISO_NAME}"
else
  echo "Hiba: Az ISO fájl nem jött létre!" >&2
  exit 1
fi
