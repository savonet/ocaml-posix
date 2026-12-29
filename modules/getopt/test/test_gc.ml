open Posix_getopt

(* Frees unreachable C strings, then reuses their memory. *)
let collect () =
  Gc.full_major ();
  Gc.full_major ();
  for _ = 1 to 5000 do
    ignore (Ctypes.CArray.of_string (String.make 24 'Z'))
  done

let check name expected got =
  if expected <> got then
    failwith (Printf.sprintf "%s: expected %S, got %S" name expected got)

let argument = "a-required-argument"
let remaining = "a-remaining-argument"

let parse name getopt argv first second =
  let got = ref "" in
  reset ();
  let rest =
    getopt argv
      [
        { name = first; arg = `None collect };
        { name = second; arg = `Required (fun s -> got := s) };
      ]
  in
  check name argument !got;
  check name remaining (String.concat "," (Array.to_list rest))

let test_unknown_long_option () =
  reset ();
  match
    getopt_long
      [| "progname"; "--unknown" |]
      [{ name = ("first", 'f'); arg = `None ignore }]
  with
    | _ -> failwith "unknown long option was accepted"
    | exception Unknown_option option ->
        check "unknown long option" "--unknown" option

let () =
  parse "getopt" getopt
    [| "progname"; "-f"; "-s"; argument; remaining |]
    'f' 's';
  if has_getopt_long then begin
    parse "getopt_long" getopt_long
      [| "progname"; "--first"; "--second"; argument; remaining |]
      ("first", 'f') ("second", 's');
    test_unknown_long_option ()
  end;
  print_endline "Getopt memory: passed"
