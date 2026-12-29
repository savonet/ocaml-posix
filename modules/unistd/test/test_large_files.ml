module U = Posix_unistd

let offset = 5_000_000_000

let check name expected got =
  if expected <> got then
    failwith (Printf.sprintf "%s: expected %d, got %d" name expected got)

let () =
  let path = Filename.temp_file "posix_unistd" "" in
  let fd = Unix.openfile path [Unix.O_RDWR] 0o600 in
  let size () = (Unix.fstat fd).Unix.st_size in
  Fun.protect
    ~finally:(fun () ->
      Unix.close fd;
      Sys.remove path)
    (fun () ->
      check "lseek" offset (U.lseek fd offset U.Seek_set);
      U.lockf fd `Lock offset;
      U.lockf fd `Unlock offset;
      U.ftruncate fd offset;
      check "ftruncate" offset (size ());
      U.truncate path (offset + 1);
      check "truncate" (offset + 1) (size ());
      check "pwrite" 1 (U.pwrite fd (Bytes.of_string "x") 0 1 offset);
      check "size after pwrite" (offset + 1) (size ());
      let buf = Bytes.create 1 in
      check "pread" 1 (U.pread fd buf 0 1 offset);
      check "pread content" (Char.code 'x') (Char.code (Bytes.get buf 0)));
  print_endline "Large files: passed"
