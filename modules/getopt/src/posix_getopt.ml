open Ctypes
include Posix_getopt_stubs.Def (Posix_getopt_generated_stubs)

type short = char
type long = string * char

type arg =
  [ `None of unit -> unit
  | `Optional of string option -> unit
  | `Required of string -> unit ]

type 'a opt = { name : 'a; arg : arg }

exception Unknown_option of string
exception Missing_argument of char

let () =
  Printexc.register_printer (function
    | Unknown_option s -> Some (Printf.sprintf "Unknown getopt option: %s" s)
    | Missing_argument c ->
        Some (Printf.sprintf "Missing argument for getopt option: %c" c)
    | _ -> None)

let opterr = getopterr ()
let optopt = getoptopt ()
let optind = getoptind ()
let optreset = getoptreset ()
let string_of_ptr p = string_from_ptr p ~length:(strlen p)
let optarg () = string_of_ptr (getoptarg ())
let print_error flag = opterr <-@ if flag then 1 else 0
let () = print_error false

let reset () =
  (* GNU *)
  if is_null optreset then optind <-@ 0
  else begin
    (* Others *)
    optreset <-@ 1;
    optind <-@ 1
  end

(* C memory only holds the raw addresses of these strings and getopt keeps
   pointers into them between calls: they must stay reachable until [f]
   returns. *)
let with_c_strings strings f =
  let strings = List.map CArray.of_string strings in
  let result = f (List.map CArray.start strings) in
  ignore (Sys.opaque_identity strings);
  result

let with_argv argv f =
  with_c_strings (Array.to_list argv) (fun args ->
      f (CArray.of_list (ptr char) (args @ [from_voidp char null])))

let remaining_argv argc _argv =
  let optind = min !@optind argc in
  Array.init (argc - optind) (fun i ->
      string_of_ptr (CArray.get _argv (optind + i)))

let apply_opt c = function
  | `None callback -> callback ()
  | `Optional callback ->
      if c = ':' then callback None else callback (Some (optarg ()))
  | `Required callback -> callback (optarg ())

let unknown_option _argv =
  let _optopt = Char.chr !@optopt in
  let unknown =
    if _optopt <> Char.chr 0 then Printf.sprintf "-%c" _optopt
    else string_of_ptr (CArray.get _argv (!@optind - 1))
  in
  raise (Unknown_option unknown)

let check_result _argv c opts select =
  if c = '?' then unknown_option _argv;
  let _optopt = if c = ':' then Char.chr !@optopt else c in
  let opt = List.find (select _optopt) opts in
  if c = ':' then begin
    match opt.arg with
      | `None _ -> assert false
      | `Optional _ -> ()
      | `Required _ -> raise (Missing_argument (Char.chr !@optopt))
  end;
  opt

let string_of_short_opt { name; arg } =
  let arg = match arg with `None _ -> "" | _ -> ":" in
  Printf.sprintf "%c%s" name arg

let getopt argv opts =
  let _argc = Array.length argv in
  with_argv argv @@ fun _argv ->
  let _short_opts = String.concat "" (List.map string_of_short_opt opts) in
  let _short_opts = ":" ^ _short_opts in
  let rec f () =
    let ret = getopt _argc (CArray.start _argv) _short_opts in
    if ret = -1 then remaining_argv _argc _argv
    else begin
      let c = Char.chr ret in
      let { arg; _ } =
        check_result _argv c opts (fun c { name; _ } -> name = c)
      in
      apply_opt c arg;
      f ()
    end
  in
  f ()

let string_of_long_opt { name; arg } =
  let arg = match arg with `None _ -> "" | _ -> ":" in
  Printf.sprintf "%c%s" (snd name) arg

let long_opt_of_opt long_name { name = _, short_name; arg } =
  let _opt = make Option.t in
  from_voidp (ptr char) (to_voidp (_opt @. Option.name)) <-@ long_name;
  let has_arg = match arg with `None _ -> 0 | _ -> 1 in
  setf _opt Option.has_arg has_arg;
  setf _opt Option.flag (from_voidp int null);
  setf _opt Option._val (Char.code short_name);
  _opt

(* getopt_long finds the end of the table by its zeroed last entry. *)
let with_long_opts opts f =
  with_c_strings
    (List.map (fun { name; _ } -> fst name) opts)
    (fun long_names ->
      let terminator =
        long_opt_of_opt (from_voidp char null)
          { name = ("", '\000'); arg = `None ignore }
      in
      f
        (CArray.of_list Option.t
           (List.map2 long_opt_of_opt long_names opts @ [terminator])))

let getopt_long_generic ~call fn argv opts =
  let _argc = Array.length argv in
  with_argv argv @@ fun _argv ->
  with_long_opts opts @@ fun _long_opts ->
  let _short_opts = String.concat "" (List.map string_of_long_opt opts) in
  let _short_opts = ":" ^ _short_opts in
  let index = allocate int 0 in
  let rec f () =
    let ret =
      Posix_errno.raise_on_none ~call (fun () ->
          fn _argc (CArray.start _argv) _short_opts (CArray.start _long_opts)
            index)
    in
    if ret = -1 then remaining_argv _argc _argv
    else begin
      let c = Char.chr ret in
      let { arg; _ } =
        check_result _argv c opts (fun c { name; _ } -> snd name = c)
      in
      apply_opt c arg;
      f ()
    end
  in
  f ()

let has_getopt_long = has_getopt_long ()
let has_getopt_long_only = has_getopt_long_only ()

let getopt_long x y z t u =
  let ret = getopt_long x y z t u in
  if has_getopt_long then Some ret else None

let getopt_long_only x y z t u =
  let ret = getopt_long_only x y z t u in
  if has_getopt_long_only then Some ret else None

let getopt_long = getopt_long_generic ~call:"getopt_long" getopt_long

let getopt_long_only =
  getopt_long_generic ~call:"getopt_long_only" getopt_long_only
