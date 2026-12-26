#!/usr/bin/env bash
set -euo pipefail

# Create a bootable yotnev6078 disk with 2 partitions:
#   1) exFAT data partition (YOTNEV)
#   2) EFI System Partition (VTOYEFI, 64 MiB FAT32)

DISK="${1:-}"
EFI_SIZE_MIB="${EFI_SIZE_MIB:-64}"
VERSION="1.0.0"

if [ -z "$DISK" ] || [ ! -b "$DISK" ]; then
    echo "Usage: sudo $0 /dev/sdX" >&2
    exit 1
fi

echo "WARNING: All data on $DISK will be erased!"
parted -s "$DISK" mklabel gpt
parted -s "$DISK" mkpart YOTNEV 1MiB "-${EFI_SIZE_MIB}MiB"
parted -s "$DISK" mkpart VTOYEFI fat32 "-${EFI_SIZE_MIB}MiB" 100%
parted -s "$DISK" set 2 esp on
partprobe "$DISK"
sleep 1

P1="${DISK}1"; [ -b "${DISK}p1" ] && P1="${DISK}p1"
P2="${DISK}2"; [ -b "${DISK}p2" ] && P2="${DISK}p2"

mkfs.exfat -n YOTNEV "$P1"
mkfs.vfat -F 32 -n VTOYEFI "$P2"

MNT="$(mktemp -d)"
trap 'umount "$MNT" 2>/dev/null || true; rmdir "$MNT" 2>/dev/null || true' EXIT
mount "$P1" "$MNT"
printf "version=%s\ndisk_uuid=%s\n" "$VERSION" "$(uuidgen)" > "$MNT/ventoy.ver"
umount "$MNT"

echo "Bootable yotnev6078 disk initialized on $DISK (P1=exFAT+ventoy.ver, P2=EFI)."
