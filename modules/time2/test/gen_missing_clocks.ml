(* Hides the SDK's clocks to reproduce the headers of macOS before 10.12. *)
let hide_sdk_clocks =
  {|
#define clockid_t sdk_clockid_t
#define clock_getres sdk_clock_getres
#define clock_gettime sdk_clock_gettime
#define clock_settime sdk_clock_settime
#include <time.h>
#undef clockid_t
#undef clock_getres
#undef clock_gettime
#undef clock_settime
#undef CLOCK_REALTIME
#undef CLOCK_MONOTONIC
#undef CLOCK_PROCESS_CPUTIME_ID
#undef CLOCK_THREAD_CPUTIME_ID
|}

let main =
  {|
#include <stdio.h>

#define CHECK_ENOSYS(call)                                                     \
  errno = 0;                                                                   \
  if (call != -1 || errno != ENOSYS) {                                         \
    fprintf(stderr, "%s did not fail with ENOSYS\n", #call);                   \
    return 1;                                                                  \
  }

int main(void) {
  clockid_t clocks[] = {CLOCK_REALTIME, CLOCK_MONOTONIC,
                        CLOCK_PROCESS_CPUTIME_ID, CLOCK_THREAD_CPUTIME_ID};
  struct timespec time = {0, 0};
  size_t i;
  for (i = 0; i < sizeof(clocks) / sizeof(clocks[0]); i++) {
    CHECK_ENOSYS(clock_getres(clocks[i], &time));
    CHECK_ENOSYS(clock_gettime(clocks[i], &time));
    CHECK_ENOSYS(clock_settime(clocks[i], &time));
  }
  printf("Missing clocks fail with ENOSYS\n");
  return 0;
}
|}

let () = print_string (hide_sdk_clocks ^ Posix_base.clock_c_headers ^ main)
