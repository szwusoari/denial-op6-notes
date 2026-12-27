#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdarg.h>
typedef int (*setopt_fn)(void*, int, ...);
static setopt_fn real_setopt;
static const char ua[] = "pacman/7.1.0 libalpm/16.0.1";
int curl_easy_setopt(void *c, int opt, ...) {
    va_list ap; va_start(ap, opt);
    unsigned long v = va_arg(ap, unsigned long);
    va_end(ap);
    if (!real_setopt) real_setopt = (setopt_fn)dlsym(RTLD_NEXT, "curl_easy_setopt");
    if (opt == 10002) real_setopt(c, 10018, ua); /* URL: give libalpm a User-Agent */
    return real_setopt(c, opt, v);
}
