// arm64e 注入探针（macOS Xcode clang 构建版）
// 目的：证明 mediaserverd / SpringBoard 会不会加载我们产出的真 arm64e dylib。
// 标记：
//   - 写 /var/mobile/Media/PhotoData/vcprobe.txt、/DCIM/vcprobe.txt、/Downloads/vcprobe.txt、/tmp/vcprobe.txt
//   - syslog: "VCPROBE-MAC loaded pid=… uid=…"

#import <Foundation/Foundation.h>
#include <stdio.h>
#include <unistd.h>
#include <syslog.h>

__attribute__((constructor)) static void vc_probe_init(void) {
    const char *paths[] = {
        "/var/mobile/Media/PhotoData/vcprobe.txt",
        "/var/mobile/Media/DCIM/vcprobe.txt",
        "/var/mobile/Media/Downloads/vcprobe.txt",
        "/tmp/vcprobe.txt",
        NULL
    };
    for (int i = 0; paths[i]; i++) {
        FILE *f = fopen(paths[i], "a");
        if (f) {
            fprintf(f, "MACOSBUILD pid=%d uid=%d\n", (int)getpid(), (int)getuid());
            fclose(f);
        }
    }
    syslog(LOG_ERR, "VCPROBE-MAC loaded pid=%d uid=%d", (int)getpid(), (int)getuid());
}
