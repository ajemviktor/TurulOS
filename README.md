# TurulOS

Debian 13 (Trixie) alapú, pehelysúlyú (`amd64`) Live és telepíthető Linux disztribúció XFCE asztali környezettel, régebbi hardverekre optimalizálva (4 GB RAM, Intel Celeron N3350 / Intel HD Graphics 500, UEFI + Legacy BIOS).

## Fő jellemzők
- **Asztali környezet:** XFCE4 + egyedi `TurulOS` greeter, `Orchis` / `TurulOS-Klasszikus` / `TurulOS-Dark` témák, `Papirus` ikonok, `Turul-Win-Dark` kurzor, `Inter` + `JetBrains Mono` betűtípusok
- **Elrendezés és megjelenés:**
  - **Turul Klasszikus** (alapértelmezett) és **Turul Dokk** elrendezés-váltó
  - Egygombos **Sötét / Világos mód** (`turulos-theme`), GTK3/GTK4 összhang, **Éjszakai fény** (`xsct`)
  - **TurulOS Üdvözlő** (`turulos-welcome`), **Vezérlőközpont** (`Super+A`), **Spotlight** (`Super+Space`), **Vágólap** (`Super+V`), **Emoji** (`Super+.`), **Gyorsbillentyű-puska** (`Super+F1`)
- **Hang és multimédia:** PipeWire + WirePlumber, `canberra` rendszerhangok és OSD (`turulos-osd`)
- **Optimalizáció és biztonság:** `zram` (`zstd`, 100% RAM), `zswap.enabled=0`, `earlyoom`, `thermald`, `tlp`, `fstrim.timer`, `journald` / `coredump` limit, `dpkg` `hu`/`en` szűrés, `ufw` tűzfal, `unattended-upgrades`, `timeshift` (`full`), Firefox ESR VA-API + `uBlock Origin`
- **Telepítő:** Calamares (`noatime,commit=60`)
- **Alkalmazások:** Firefox ESR, Thunar (egyedi jobbklikk műveletekkel), XFCE Terminal, Mousepad, Ristretto, Zathura, VLC, LibreOffice, GIMP, NetworkManager + `non-free-firmware`

## .iso készítése

### 1. GitHub Actions (ajánlott)
**Actions → Build TurulOS Live ISO → Run workflow** (`profile`: `full` vagy `lite`). A kész `.iso` az Artifactok között és Release-ben érhető el.

### 2. Helyben Debian / Ubuntu Linuxon
```bash
sudo apt update && sudo apt install -y live-build debootstrap xorriso isolinux syslinux-common grub-pc-bin grub-efi-amd64-bin mtools squashfs-tools dosfstools
sudo ./build.sh full
sudo ./build.sh lite
```
Kimenet: `TurulOS-trixie-amd64.iso` (full) vagy `TurulOS-trixie-lite-amd64.iso` (lite).
