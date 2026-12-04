# TurulOS

Debian 13 (Trixie) alapú, pehelysúlyú (`amd64`) Live Linux disztribúció XFCE asztali környezettel, régebbi hardverekre is optimalizálva (4 GB RAM, Intel Celeron N3350 / Intel HD Graphics 500 támogatás, UEFI + Legacy BIOS).

## Fő jellemzők
- **Asztali környezet:** XFCE4 + LightDM (`Arc-Dark` téma, `Papirus-Dark` ikonok, egyedi TurulOS háttér)
- **Elrendezés-váltó (`TurulOS Elrendezés` a Beállításkezelőben):**
  - **Turul Dokk** (alapértelmezett): felső állapotsor + alul középre igazított dokk, bal oldali ablakgombokkal
  - **Turul Klasszikus**: hagyományos alsó tálca bal oldali menüvel és jobb oldali ablakgombokkal
- **Nyelv:** Magyar (`hu_HU.UTF-8`, `hu` billentyűzet)
- **Alapértelmezett szoftverek:** Firefox ESR, Thunar, XFCE Terminal, Mousepad, LibreOffice, VLC, GIMP, NetworkManager + `non-free-firmware` (Wi-Fi / Intel driverek)

## .iso készítése

### 1. GitHub Actions (ajánlott)
Töltsd fel a repót GitHubra, majd az **Actions → Build TurulOS Live ISO → Run workflow** gombbal indítható a build. A kész `.iso` az Artifactok közül letölthető.

### 2. Helyben Debian / Ubuntu Linuxon
```bash
sudo apt update && sudo apt install -y live-build debootstrap xorriso isolinux syslinux-common grub-pc-bin grub-efi-amd64-bin mtools squashfs-tools dosfstools
sudo ./build.sh
```
A kimenet: `TurulOS-trixie-amd64.iso`.
