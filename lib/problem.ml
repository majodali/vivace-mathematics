(* Problems, answers and working (docs/model.md, sections 5 to 7). *)

open Expr

type given =
  | Let_be of string * ty
  | Suppose of statement

type wanted = Every | The | One

type question =
  | Find of { unknowns : (string * ty) list; where : statement; wanted : wanted }
  | Decide of statement

type problem = {
  title : string;
  of_type : string;
  given : given list;
  question : question;
}

type part =
  | Is of string * expr
  | Any of { name : string; where : statement }     (* every one that meets this *)

type solution = part list
type answer = Solutions of (statement * solution list) list

type relation = Same | May_add | May_lose
type reason = { rule : string; cites : string list }
type working = line list

and line =
  | Start of expr
  | Step of { relation : relation; gives : statement; by : reason }
  | Try of { solution : solution; holds : bool }
  | Cases of (statement * working) list

type support =
  | Proved of string
  | Attested of string
  | Tested of string
  | Proposed of string

type claims = { right : support; complete : support; covering : support }

let all = function [] -> true_ | e :: r -> List.fold_left both e r
