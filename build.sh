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
PROFILE="${1:-${TURULOS_PROFILE:-full}}"
if [[ "${PROFILE}" != "full" && "${PROFILE}" != "lite" ]]; then
  echo "Hiba: Érvénytelen profil: ${PROFILE} (használható: full | lite)" >&2
  exit 1
fi
if [[ "${PROFILE}" == "lite" ]]; then
  ISO_NAME="TurulOS-${DISTRO}-lite-${ARCH}.iso"
else
  ISO_NAME="TurulOS-${DISTRO}-${ARCH}.iso"
fi

PKG_LIST="config/package-lists/turulos.list.chroot"
PKG_BACKUP=""
restore_pkg_list() {
  if [[ -n "${PKG_BACKUP}" && -f "${PKG_BACKUP}" ]]; then
    mv -f "${PKG_BACKUP}" "${PKG_LIST}"
  fi
}
trap restore_pkg_list EXIT

if [[ "${PROFILE}" == "lite" && -f "${PKG_LIST}" ]]; then
  PKG_BACKUP="$(mktemp)"
  cp -f "${PKG_LIST}" "${PKG_BACKUP}"
  grep -vxE 'libreoffice-.*|gimp|gnome-software|gnome-software-plugin-flatpak|flatpak|timeshift' "${PKG_BACKUP}" > "${PKG_LIST}"
fi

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
  --bootappend-live "boot=live components locales=hu_HU.UTF-8 keyboard-layouts=hu noautologin quiet splash zswap.enabled=0" \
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

echo "==> ISO build indítása (profil: ${PROFILE})..."
lb build

if [[ -f "live-image-${ARCH}.hybrid.iso" ]]; then
  mv "live-image-${ARCH}.hybrid.iso" "${ISO_NAME}"
  echo "==> Kész: ${ISO_NAME}"
else
  echo "Hiba: Az ISO fájl nem jött létre!" >&2
  exit 1
fi
