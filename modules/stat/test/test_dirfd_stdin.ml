let () =
  let dir = Filename.temp_file "posix_stat" "" in
  Sys.remove dir;
  Unix.mkdir dir 0o700;
  Fun.protect
    ~finally:(fun () -> Unix.rmdir dir)
    (fun () ->
      let fd = Unix.openfile dir [Unix.O_RDONLY] 0 in
      Unix.dup2 fd Unix.stdin;
      Unix.close fd;
      let { Posix_stat.st_ino; _ } = Posix_stat.fstatat ~dirfd:Unix.stdin "." in
      assert (Posix_types.Ino.to_int st_ino = (Unix.stat dir).Unix.st_ino));
  print_endline "Stdin as dirfd: passed"
