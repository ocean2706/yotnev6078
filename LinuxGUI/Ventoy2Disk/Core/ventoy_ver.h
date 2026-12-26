#ifndef _VENTOY_VER_H
#define _VENTOY_VER_H

#define VENTOY_VER_FILENAME "ventoy.ver"

typedef struct ventoy_ver_meta {
    char version[32];
    char disk_uuid[64];
} ventoy_ver_meta_t;

int ventoy_ver_write(const char *mount_path, const ventoy_ver_meta_t *meta);
int ventoy_ver_read(const char *mount_path, ventoy_ver_meta_t *meta);

#endif /* _VENTOY_VER_H */
