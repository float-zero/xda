#ifndef CONFIG_H
#define CONFIG_H

#define ENABLE_BACKTRACES 0
#define ENABLE_CRASH_OVERRIDES 0
#define LLVM_ENABLE_CRASH_DUMPS 0
#define LLVM_WINDOWS_PREFER_FORWARD_SLASH 0

/* musl on OHOS: no execinfo.h backtrace */
/* #undef HAVE_BACKTRACE */
/* #undef HAVE_BACKTRACE_HEADERS */

#define HAVE_DECL_ARC4RANDOM 0
#define HAVE_DECL_FE_ALL_EXCEPT 1
#define HAVE_DECL_FE_INEXACT 1
#define HAVE_DECL_STRERROR_S 0

#define HAVE_DLFCN_H 1
#define HAVE_DLOPEN 1
/* musl: dladdr unavailable */
/* #undef HAVE_DLADDR */

#define HAVE_ERRNO_H 1
#define HAVE_FCNTL_H 1
#define HAVE_FENV_H 1
#define HAVE_FUTIMENS 1
/* #undef HAVE_FUTIMES */
#define HAVE_GETPAGESIZE 1
#define HAVE_GETRLIMIT 1
#define HAVE_GETRUSAGE 1
#define HAVE_ISATTY 1

#define HAVE_LIBPTHREAD 0
#define HAVE_LINK_H 1
/* #undef HAVE_MALLCTL */
/* #undef HAVE_MALLINFO */
/* #undef HAVE_MALLINFO2 */
#define HAVE_POSIX_SPAWN 1
#define HAVE_PREAD 1
#define HAVE_PTHREAD_H 1
#define HAVE_PTHREAD_GETNAME_NP 1
#define HAVE_PTHREAD_SETNAME_NP 1
#define HAVE_PTHREAD_MUTEX_LOCK 1
#define HAVE_PTHREAD_RWLOCK_INIT 1
#define HAVE_SBRK 1
#define HAVE_SETENV 1
#define HAVE_SETRLIMIT 1
#define HAVE_SIGALTSTACK 1
#define HAVE_SIGNAL_H 1
#define HAVE_STRERROR_R 1
#define HAVE_SYSCONF 1
#define HAVE_SYS_IOCTL_H 1
#define HAVE_SYS_MMAN_H 1
#define HAVE_SYS_PARAM_H 1
#define HAVE_SYS_RESOURCE_H 1
#define HAVE_SYS_STAT_H 1
#define HAVE_SYS_TIME_H 1
#define HAVE_SYS_TYPES_H 1
#define HAVE_TERMIOS_H 1
#define HAVE_UNISTD_H 1

/* zlib/zstd disabled for this standalone build */
/* #undef LLVM_ENABLE_ZLIB */
/* #undef LLVM_ENABLE_ZSTD */
/* #undef LLVM_ENABLE_TERMINFO */
#define LLVM_ENABLE_LIBXML2 0

#define LTDL_SHLIB_EXT ".so"

/* normally provided by cmake (config.h.cmake) */
#define BUG_REPORT_URL "https://github.com/llvm/llvm-project/issues/"
#define HOST_LINK_VERSION "17.0.6"

#endif
