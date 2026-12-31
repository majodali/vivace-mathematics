(* Puts the page and all it needs into one file. In the page and its style sheet:

     {{file NAME}}         the text of a file
     {{font NAME}}         a font, as data
     {{problems NAME ...}} problem files, as data *)

let read name = In_channel.with_open_bin name In_channel.input_all

let base64 s =
  let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" in
  let n = String.length s in
  let at i = if i < n then Char.code s.[i] else 0 in
  String.init ((n + 2) / 3 * 4) (fun k ->
      let i = k / 4 * 3 in
      let v = (at i lsl 16) lor (at (i + 1) lsl 8) lor at (i + 2) in
      if i + (k mod 4) > n then '=' else letters.[(v lsr (18 - (6 * (k mod 4)))) land 63])

(* As a string of JavaScript that can stand in a page. *)
let quoted s =
  let b = Buffer.create (String.length s + 100) in
  Buffer.add_char b '"';
  String.iter (function
    | '"' -> Buffer.add_string b "\\\"" | '\\' -> Buffer.add_string b "\\\\" | '\n' -> Buffer.add_string b "\\n"
    | '<' -> Buffer.add_string b "\\u003c" | c -> Buffer.add_char b c) s;
  Buffer.add_char b '"';
  Buffer.contents b

let find s part from =
  let n = String.length s and k = String.length part in
  let rec go i = if i + k > n then None else if String.sub s i k = part then Some i else go (i + 1) in
  go from

let rec fill text =
  let b = Buffer.create (String.length text) in
  let rec go i = match find text "{{" i with
    | None -> Buffer.add_substring b text i (String.length text - i)
    | Some j ->
        let k = match find text "}}" j with Some k -> k | None -> failwith "{{ without }}" in
        Buffer.add_substring b text i (j - i);
        (match String.split_on_char ' ' (String.sub text (j + 2) (k - j - 2)) with
         | [ "file"; name ] ->
             let inside = read name in
             if find inside "</script" 0 <> None then failwith (name ^ " would end the script it stands in");
             Buffer.add_string b (if Filename.check_suffix name ".css" then fill inside else inside)
         | [ "font"; name ] -> Buffer.add_string b ("data:font/woff2;base64," ^ base64 (read name))
         | "problems" :: names -> Buffer.add_string b ("[" ^ String.concat "," (List.map (fun n -> quoted (read n)) names) ^ "]")
         | l -> failwith ("not known: " ^ String.concat " " l));
        go (k + 2) in
  go 0;
  Buffer.contents b

let () = print_string (fill (read Sys.argv.(1)))
