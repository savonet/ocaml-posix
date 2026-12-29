let () =
  let path = Posix_unistd.(confstr cs_path) in
  assert (path <> "");
  assert (not (String.contains path '\000'));
  print_endline "Confstr: passed"
