# yotnev6078 — `ventoy.ver` Identification

Replaces raw sector signing / rigid 2-partition magic with a portable `ventoy.ver` metadata file on the target partition.

## Format (`ventoy.ver`)
```ini
version=1.0.0
disk_uuid=00000000-0000-0000-0000-000000000000
```

- **Install / Upgrade:** Installer writes/reads `ventoy.ver` instead of raw sector signatures.
- **Boot / Initramfs:** GRUB 2 and OS drivers locate the partition via `ventoy.ver` (`disk_uuid`) + filesystem `UUID`/`LABEL`.
