module Constants = Posix_base.Generators.Types (struct
  module Types = Posix_time2_constants.Def

  let c_headers =
    Posix_base.clock_c_headers
    ^ {|
#include <sys/time.h>

// macOS does not define TIMER_ABSTIME:
#ifdef __MACH__

#ifndef TIMER_ABSTIME
#define TIMER_ABSTIME 1
#endif

#endif

#define FD_SET_SIZE sizeof(fd_set)
#define FD_SET_ALIGNMENT offsetof(struct { char c; fd_set x; }, x)
|}
end)

let () = Constants.gen ()
