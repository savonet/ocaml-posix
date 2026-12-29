open Posix_time2

let test_negative_duration () =
  match
    clock_nanosleep ~absolute:false ~clock:`Monotonic (Timespec.create (-1L) 0L)
  with
    | () -> failwith "negative duration was accepted"
    | exception Unix.Unix_error (Unix.EINVAL, "clock_nanosleep", _) -> ()

let test_past_deadline () =
  let past = Timespec.sub_nsec 1L (clock_gettime `Monotonic) in
  clock_nanosleep ~absolute:true ~clock:`Monotonic past;
  let past = Timespec.sub_sec 1L (clock_gettime `Monotonic) in
  clock_nanosleep ~absolute:true ~clock:`Monotonic past

let () =
  try
    test_negative_duration ();
    test_past_deadline ();
    print_endline "Clock nanosleep: passed"
  with Unix.Unix_error (Unix.ENOSYS, _, _) ->
    print_endline "Clock nanosleep: skipped, no system clock"
