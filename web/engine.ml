(* The engine for the page. The same code runs twice: in a worker, which holds the
   session, and in the page itself, where it only draws. *)

open Js_of_ocaml
open Vivace_mathematics

let str = Js.to_string

(* {1 The session} Every call gives data as text (lib/page.ml). *)

let work : (Work.t * Plane.view option) option ref = ref None

let answer f = Q.left := max_int; Js.string (Page.to_string (Page.guard f))
let with_work f = answer (fun () -> match !work with Some (w, _) -> f w | None -> File.refuse "nothing is open")
let seen w = Page.state ?view:(Option.bind !work snd) w
let came result w = match result with Page.O l -> Page.O (l @ [ ("state", seen w) ]) | j -> j

let open_ text number = answer (fun () ->
    let w, view = Page.open_ (str text) number in
    work := Some (w, view);
    Page.O [ ("came", S "done"); ("state", seen w) ])
let question x text suppose = answer (fun () ->
    let suppose = List.filter (( <> ) "") (List.map String.trim (String.split_on_char '\n' (str suppose))) in
    Page.O [ ("came", S "done"); ("text", S (Page.question ~x:(str x) ~suppose (str text))) ])
let perform text = with_work (fun w -> came (Page.perform w (str text)) w)
let undo () = with_work (fun w -> ignore (Work.undo w); came (Page.O [ ("came", S "done") ]) w)
let back number = with_work (fun w -> Work.back w number; came (Page.O [ ("came", S "done") ]) w)
let help () = Js.string Operation.help
let offers at = with_work (fun w -> Page.offers w (Js.Opt.case at (fun () -> None) (fun s -> Some (str s))))
(* Less work is allowed than for the operation itself, so that nobody waits for it long. *)
let preview text = with_work (fun w ->
    try Q.within 400_000 (fun () -> Page.preview w (str text)) with Q.Too_large -> Page.O [ ("came", S "unknown") ])

(* {1 Drawing} *)

let read = Hashtbl.create 50
let names_of names = List.map (fun n -> (str n, Expr.Real)) (Array.to_list (Js.to_array names))
let kept kind names text =
  let key = (kind, names, str text) in
  match Hashtbl.find_opt read key with
  | Some e -> e
  | None ->
      (* "every x" is `true` in the model, and nobody types that *)
      let e = if str text = "true" then Expr.true_ else (if kind = "value" then Text.value else Text.statement) names (str text) in
      Hashtbl.replace read key e; e

let flat l = Js.array (Array.map Js.number_of_float (Array.of_list (List.concat_map (fun (a, b) -> [ a; b ]) l)))
let list l = Js.array (Array.of_list l)
let number v = Js.float_of_number v

(* The names are the givens and then the unknown. The values are of the givens, or of both. *)
let values names l =
  let l = Js.to_array l in
  List.mapi (fun i v -> (fst (List.nth names i), Js.float_of_number v)) (Array.to_list l)
let curve names given text from upto =
  let names = names_of names in
  let x = fst (List.nth names (List.length names - 1)) in
  let c = Plane.curve (values names given) x (kept "value" names text) (number from) (number upto) in
  Js.Unsafe.obj [| ("runs", Js.Unsafe.inject (list (List.map flat c.runs))); ("holes", Js.Unsafe.inject (flat c.holes)) |]
let value names given text =
  let names = names_of names in Js.number_of_float (Plane.value (values names given) (kept "value" names text))
let holds names given text =
  let names = names_of names in Js.bool (Plane.holds (values names given) (kept "statement" names text))
(* Where a condition on one name changes, while the others keep their values. *)
let changes names given which text from upto =
  let names = names_of names in
  list (List.map Js.number_of_float
          (Plane.changes (List.remove_assoc (str which) (values names given)) (str which) (kept "statement" names text) (number from) (number upto)))
let bands names given text from upto =
  let names = names_of names in
  let x = fst (List.nth names (List.length names - 1)) in
  flat (Plane.bands (values names given) x (kept "statement" names text) (number from) (number upto))

let () =
  let call = Js.Unsafe.inject in
  Js.Unsafe.set Js.Unsafe.global (Js.string "vivace") (Js.Unsafe.obj [|
    ("open", call (Js.wrap_callback open_)); ("question", call (Js.wrap_callback question));
    ("perform", call (Js.wrap_callback perform)); ("undo", call (Js.wrap_callback undo)); ("back", call (Js.wrap_callback back));
    ("help", call (Js.wrap_callback help)); ("offers", call (Js.wrap_callback offers)); ("preview", call (Js.wrap_callback preview));
    ("curve", call (Js.wrap_callback curve)); ("value", call (Js.wrap_callback value)); ("holds", call (Js.wrap_callback holds));
    ("changes", call (Js.wrap_callback changes)); ("bands", call (Js.wrap_callback bands)) |])
