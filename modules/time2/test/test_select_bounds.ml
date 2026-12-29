let () =
  let fd : Unix.file_descr = Obj.magic Posix_time2_types.fd_setsize in
  match
    Posix_time2.select [fd] [] [] (Some (Posix_time2.Timeval.create 0L 0L))
  with
    | _ -> failwith "out of range file descriptor was accepted"
    | exception Failure message ->
        assert (message = "invalid Unix.file_descriptor!");
        print_endline "Select bounds: passed"
