open Posix_socket_unix

let check_length length =
  let path = String.make length 'a' in
  match to_unix_sockaddr (from_unix_sockaddr (Unix.ADDR_UNIX path)) with
    | Unix.ADDR_UNIX got when got = path -> ()
    | _ -> failwith (Printf.sprintf "path of length %d was altered" length)

let () =
  for length = 1 to SockaddrUnix.sun_path_len do
    check_length length
  done;
  print_endline "Path lengths: passed"
