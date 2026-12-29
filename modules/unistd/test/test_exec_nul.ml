module U = Posix_unistd

let check call exec =
  match exec () with
    | () -> failwith (call ^ " returned")
    | exception Unix.Unix_error (Unix.EINVAL, name, _) when name = call -> ()

(* The program does not exist: accepting the string raises ENOENT. *)
let program = "/nonexistent/program"
let nul = "before\000after"

let () =
  check "execv" (fun () -> U.execv program [nul]);
  check "execv" (fun () -> U.execv (program ^ nul) []);
  check "execvp" (fun () -> U.execvp program [nul]);
  check "execve" (fun () -> U.execve program [nul] []);
  check "execve" (fun () -> U.execve program [] [nul]);
  print_endline "Exec NUL: passed"
