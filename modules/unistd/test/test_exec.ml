module U = Posix_unistd

let script = "printf '%s|' \"$#\" \"$@\" \"$POSIX_UNISTD_TEST\""
let args = ["-c"; script; "sh"; "first"; "second argument"]

let output_of exec =
  let read_fd, write_fd = Unix.pipe ~cloexec:true () in
  match Unix.fork () with
    | 0 ->
        Unix.dup2 write_fd Unix.stdout;
        (try exec () with exn -> prerr_endline (Printexc.to_string exn));
        exit 1
    | pid ->
        Unix.close write_fd;
        let channel = Unix.in_channel_of_descr read_fd in
        let output = input_line channel in
        close_in channel;
        let _, status = Unix.waitpid [] pid in
        assert (status = Unix.WEXITED 0);
        output

let check name expected exec =
  let output = output_of exec in
  if output <> expected then
    failwith (Printf.sprintf "%s: expected %S, got %S" name expected output)

let () =
  Unix.putenv "POSIX_UNISTD_TEST" "inherited";
  check "execv" "2|first|second argument|inherited|" (fun () ->
      U.execv "/bin/sh" args);
  check "execvp" "2|first|second argument|inherited|" (fun () ->
      U.execvp "sh" args);
  check "execve" "2|first|second argument|explicit|" (fun () ->
      U.execve "/bin/sh" args ["POSIX_UNISTD_TEST=explicit"]);
  print_endline "Exec: passed"
