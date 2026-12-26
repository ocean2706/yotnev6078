#!/usr/bin/env bash
set -euo pipefail

# Create a bootable yotnev6078 disk with 2 partitions:
#   1) P1: EFI System Partition (VTOYEFI, 128 MiB FAT32) + ventoy.ver
#   2) P2: exFAT data partition (YOTNEV, up to 100% of disk)

DISK="${1:-}"
EFI_SIZE_MIB="${EFI_SIZE_MIB:-128}"
VERSION="1.0.0"

if [ -z "$DISK" ] || [ ! -b "$DISK" ]; then
    echo "Usage: sudo $0 /dev/sdX" >&2
    exit 1
fi

if command -v parted >/dev/null 2>&1; then
    parted -s "$DISK" mklabel gpt
    parted -s "$DISK" mkpart VTOYEFI fat32 1MiB "$((EFI_SIZE_MIB + 1))MiB"
    parted -s "$DISK" set 1 esp on
    parted -s "$DISK" mkpart YOTNEV "$((EFI_SIZE_MIB + 1))MiB" 100%
elif command -v sfdisk >/dev/null 2>&1; then
    sfdisk "$DISK" <<EOF
label: gpt
size=${EFI_SIZE_MIB}M, type=C12A7328-F81F-11D2-BA4B-00A0C93EC93B, name="VTOYEFI"
type=EBD0A0A2-B9E5-4433-87C0-68B6B72699C7, name="YOTNEV"
EOF
elif command -v sgdisk >/dev/null 2>&1; then
    sgdisk --zap-all "$DISK"
    sgdisk -n 1:0:+${EFI_SIZE_MIB}M -t 1:ef00 -c 1:VTOYEFI "$DISK"
    sgdisk -n 2:0:0 -t 2:0700 -c 2:YOTNEV "$DISK"
else
    echo "Error: no supported partitioning tool found (need parted, sfdisk, or sgdisk)." >&2
    exit 1
fi

command -v partprobe >/dev/null 2>&1 && partprobe "$DISK" || true
sleep 1

P1="${DISK}1"; [ -b "${DISK}p1" ] && P1="${DISK}p1"
P2="${DISK}2"; [ -b "${DISK}p2" ] && P2="${DISK}p2"

mkfs.vfat -F 32 -n VTOYEFI "$P1"
mkfs.exfat -n YOTNEV "$P2"

MNT="$(mktemp -d)"
trap 'umount "$MNT" 2>/dev/null || true; rmdir "$MNT" 2>/dev/null || true' EXIT
mount "$P1" "$MNT"
printf "version=%s\ndisk_uuid=%s\n" "$VERSION" "$(uuidgen)" > "$MNT/ventoy.ver"
umount "$MNT"

echo "Bootable yotnev6078 disk initialized on $DISK (P1=EFI+ventoy.ver, P2=exFAT 100%)."
