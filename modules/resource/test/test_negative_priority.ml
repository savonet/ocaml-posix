open Posix_resource

let () =
  match setpriority prio_process 0 (-1) with
    | () ->
        assert (getpriority prio_process 0 = -1);
        print_endline "Negative priority: passed"
    | exception Unix.Unix_error ((Unix.EACCES | Unix.EPERM), _, _) ->
        print_endline "Negative priority: skipped, needs privileges"
