open Posix_resource

(* Above the highest process ID of supported systems. *)
let missing_pid = 999_999_999

let () =
  match getpriority prio_process missing_pid with
    | priority -> failwith (Printf.sprintf "got priority %d" priority)
    | exception Unix.Unix_error (Unix.ESRCH, "getpriority", _) ->
        print_endline "Getpriority error: passed"
