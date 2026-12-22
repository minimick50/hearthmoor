/* The ready-made ANGLE library was built with a newer mingw-w64 than Ubuntu 24.04 has. On 64-bit Windows these are the same
   functions under other names. Newer versions of mingw-w64 do not need this file. */
#include <pthread.h>
#include <time.h>
#include <wchar.h>
int pthread_cond_timedwait64(pthread_cond_t *c, pthread_mutex_t *m, const struct timespec *t) { return pthread_cond_timedwait(c, m, t); }
int nanosleep64(const struct timespec *a, struct timespec *b) { return nanosleep(a, b); }
size_t (*__imp_mbsrtowcs)(wchar_t *, const char **, size_t, mbstate_t *) = mbsrtowcs;
