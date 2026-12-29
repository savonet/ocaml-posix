module U = Posix_unistd

let check name expected got =
  if expected <> got then
    failwith (Printf.sprintf "%s: expected %S, got %S" name expected got)

let contents fd len =
  let buf = Bytes.create len in
  ignore (Unix.lseek fd 0 Unix.SEEK_SET);
  let count = Unix.read fd buf 0 len in
  Bytes.sub_string buf 0 count

let test_write fd =
  let buf = Bytes.of_string "abcdef" in
  assert (U.write fd buf 2 3 = 3);
  check "write" "cde" (contents fd 10);
  assert (U.pwrite fd buf 4 2 1 = 2);
  check "pwrite" "cef" (contents fd 10)

let test_read fd =
  ignore (Unix.lseek fd 0 Unix.SEEK_SET);
  let buf = Bytes.make 6 '.' in
  assert (U.read fd buf 2 3 = 3);
  check "read" "..cef." (Bytes.to_string buf);
  let buf = Bytes.make 6 '.' in
  assert (U.pread fd buf 3 2 1 = 2);
  check "pread" "...ef." (Bytes.to_string buf)

(* Copying more than the requested length would overflow the C buffer. *)
let test_large_buffer fd =
  let buf = Bytes.make 10_000_000 'x' in
  assert (U.pwrite fd buf 9_999_999 1 0 = 1);
  check "large buffer" "xef" (contents fd 10)

let test_overflowing_range fd =
  match U.write fd (Bytes.create 4) max_int 1 with
    | _ -> failwith "write accepted an overflowing range"
    | exception Invalid_argument _ -> ()

let () =
  let path = Filename.temp_file "posix_unistd" "" in
  let fd = Unix.openfile path [Unix.O_RDWR] 0o600 in
  Fun.protect
    ~finally:(fun () ->
      Unix.close fd;
      Sys.remove path)
    (fun () ->
      test_write fd;
      test_read fd;
      test_large_buffer fd;
      test_overflowing_range fd);
  print_endline "Buffer offsets: passed"
