#include <stdio.h>
#include <string.h>
#include "ventoy_ver.h"

int ventoy_ver_write(const char *mount_path, const ventoy_ver_meta_t *meta) {
    char path[512];
    snprintf(path, sizeof(path), "%s/%s", mount_path, VENTOY_VER_FILENAME);
    FILE *fp = fopen(path, "w");
    if (!fp) return -1;
    fprintf(fp, "version=%s\ndisk_uuid=%s\n", meta->version, meta->disk_uuid);
    fclose(fp);
    return 0;
}

int ventoy_ver_read(const char *mount_path, ventoy_ver_meta_t *meta) {
    char path[512];
    snprintf(path, sizeof(path), "%s/%s", mount_path, VENTOY_VER_FILENAME);
    FILE *fp = fopen(path, "r");
    if (!fp) return -1;
    char line[128];
    while (fgets(line, sizeof(line), fp)) {
        if (sscanf(line, "version=%31s", meta->version) == 1) continue;
        if (sscanf(line, "disk_uuid=%63s", meta->disk_uuid) == 1) continue;
    }
    fclose(fp);
    return 0;
}
