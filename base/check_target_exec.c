#include <stdio.h>
#include <string.h>

/* Without --target-exec, dune runs the host's build of this program. */
int main(int argc, char **argv) {
  if (argc == 2 && strcmp(argv[1], BUILD_CONTEXT) == 0)
    return 0;

  fprintf(stderr,
          "Generators for %s would run as %s binaries. Cross builds need "
          "--target-exec <toolchain>=<wrapper> or DUNE_TARGET_EXEC.\n",
          argc == 2 ? argv[1] : "this context", BUILD_CONTEXT);
  return 1;
}
