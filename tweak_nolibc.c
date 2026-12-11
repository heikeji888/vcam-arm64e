// 无头文件版探针：只用 libc 符号，便于在非 Apple 环境交叉编译。
extern void *fopen(const char *, const char *);
extern int fprintf(void *, const char *, ...);
extern int fclose(void *);
extern int getpid(void);
extern unsigned getuid(void);
extern void syslog(int, const char *, ...);

__attribute__((constructor)) static void vc_probe_init(void) {
    const char *paths[] = {
        "/var/mobile/Media/PhotoData/vcprobe.txt",
        "/var/mobile/Media/DCIM/vcprobe.txt",
        "/var/mobile/Media/Downloads/vcprobe.txt",
        "/tmp/vcprobe.txt",
        0
    };
    for (int i = 0; paths[i]; i++) {
        void *f = fopen(paths[i], "a");
        if (f) {
            fprintf(f, "LINUXCI pid=%d uid=%u\n", getpid(), getuid());
            fclose(f);
        }
    }
    syslog(3, "VCPROBE-LINUX loaded pid=%d", getpid());
}
