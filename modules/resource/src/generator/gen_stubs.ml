module Stubs = Posix_base.Generators.Stubs (struct
  module Stubs = Posix_resource_stubs.Def

  let c_headers =
    {|
#include <errno.h>
#include <sys/resource.h>
#include <sys/time.h>

/* -1 is also a valid priority: only errno tells it from an error. It is read
   here because OCaml code running after the call can change it. */
static inline int posix_resource_getpriority(int which, int who, int *error) {
  errno = 0;
  int priority = getpriority(which, who);
  *error = priority == -1 ? errno : 0;
  return priority;
}
|}

  let concurrency = Cstubs.unlocked
  let prefix = "posix_resource"
end)

let () = Stubs.gen ()
