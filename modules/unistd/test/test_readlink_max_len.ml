let () =
  let link_name = Filename.temp_file "posix_unistd" "" in
  Sys.remove link_name;
  let target = String.make 200 'a' in
  Unix.symlink target link_name;
  Fun.protect
    ~finally:(fun () -> Sys.remove link_name)
    (fun () ->
      assert (Posix_unistd.readlink link_name = target);
      assert (Posix_unistd.readlink ~max_len:16 link_name = String.make 16 'a'));
  print_endline "Readlink max_len: passed"
