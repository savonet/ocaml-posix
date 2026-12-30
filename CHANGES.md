# 4.1.0 (2026-12-30)
* Cross-compile with the same rules as native builds, using dune's `--target-exec`.
  Requires dune 3.22. Cross builds must now pass `--target-exec` or set
  `DUNE_TARGET_EXEC`.
* Fix build of `posix-types` and `posix-time2` on macOS before 10.12, which has no
  `clockid_t` or `clock_*` functions. The `clock_*` functions raise `ENOSYS`
  there (#36).
* Fix `posix-unistd` `read`, `write`, `pread` and `pwrite` ignoring the buffer
  offset. `write` and `pwrite` could also overflow a C buffer.
* Fix `posix-unistd` `execv`, `execve` and `execvp` passing unterminated argument
  lists, and silently cutting arguments at the first NUL byte.
* Fix `posix-unistd` file offsets and sizes being truncated to 32 bits.
* Fix `posix-unistd` `readlink` overflowing its buffer when `max_len` is below
  1024, `confstr` returning a trailing NUL, and `gethostname` with names of the
  maximum length.
* Fix `posix-getopt` crashing or returning wrong values when a garbage collection
  happens while parsing, and reading past the end of the long options table.
* Fix `posix-socket-unix` reading past the end of socket paths.
* Fix `posix-resource` `getpriority` raising when the priority is -1.
* Fix `posix-stat` `*at` functions ignoring `~dirfd:Unix.stdin`.
* Fix errors reported by `posix-time2` `clock_nanosleep` and `posix-signal`
  `pthread_sigmask`.
* Fix `posix-time2` `clock_nanosleep` failing on macOS when an absolute deadline
  is in the past.
* Fix `posix-time2` `select` accepting a file descriptor equal to `FD_SETSIZE`.
* Fix `posix-socket` `getnameinfo` crashing on a null address with musl (#2).
* Remove the `dune-configurator` dependency from `posix-socket`.

# 4.0.2 (2026-03-02)
* Fixed segfault on 32bit architecture with enabled. LFS is enabled by default
  now on 32bit architectures.
* Fix crash when passing wrong socketlen in getnameinfo. Thanks to @glondu
* Fix `optopt` type in `posix-getopt` (should be `int`, not `char`). Thanks to @glondu
* Fix `utimes` in `posix-time2`: it now takes separate `~last_access` and
  `~last_modification` arguments instead of a single `Timeval.t`. Thanks to @glondu
* Fix Hurd support: `errno` is a `nativeint` on Hurd, `clock_nanosleep` and
  `PROCESS_CPUTIME` are not available on Hurd. Thanks to @glondu
* Reorganize internal build: all modules moved under `modules/` with improved
  cflags handling

# 4.0.1 (2026-01-10)
* Add wrapper for freebsd's non-posix compliant `setpgrp`.

# 4.0.0 (2026-01-01)
* Add `posix-errno`, remove all use of `unix_errno`.
* Add `posix-stat`.
* Add `posix-resource`.
* Add `posix-unistd`.
* Add support for `posix-socket` `EAI_*` errors.

# 3.1.0 (2025-12-22)
* all: Bump dune to 3.20
* posix-socket: Remove sa_data.
* posix-socket: Fix ai_family field type of struct addrinfo. Thanks to @glondu
* posix-math2: Remove dependency on unix-errno, finish porting to proper windows/cross build.
* Fix CHANGES, sorry!
