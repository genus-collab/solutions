(* diag-supp.wls -- agent p3, 6 Oct 2026.  Diagnostic (no verdict): which multi-indices allowed by the support rule have a vanishing
   coefficient, per column, in the output data/e7-jz-b.m of e7-jz-b.wls run 1. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
PROJ = "G:/My Drive/Projects/TypeECRC";
gd = Get[PROJ <> "/scripts/data/e7/e7-group-data.m"]; Cart = "Cart" /. gd; rk = 7; dd = {1, 1, 1, 2, 3, 4, 5};
B = Get[FileNameJoin[{myDir, "data", "e7-jz-b.m"}]];
adj[i_] := Select[Range[rk], # != i && Cart[[i, #]] == -1 &];
connectedQ[s_] := Module[{seen = {First[s]}, front = {First[s]}, nx}, While[front =!= {}, nx = Complement[Intersection[Union @@ (adj /@ front), s], seen]; seen = Union[seen, nx]; front = nx]; Sort[seen] === Sort[s]];
meet = B["meet"]; cols = B["colNames"];
Do[Module[{cf = B["coef"][[e, 2]], al, zer},
   al = Select[Keys[cf], Module[{s = Flatten[Position[#, _?Positive]]}, connectedQ[s] && Intersection[s, meet[[e]]] =!= {}] &];
   zer = Select[al, Flatten[{cf[#]}] === ConstantArray[0, Length[Flatten[{cf[#]}]]] &];
   Print[cols[[e]], ": allowed ", Length[al], ", zero among them ", Length[zer]];
   Print["   zero allowed b (b, <b,d>): ", Table[{b, b . dd}, {b, zer}]];
   If[e == 8, Print["   omega: delta_C zero but delta'_C nonzero: ", Select[al, cf[#][[1]] === 0 && cf[#][[2]] =!= 0 &]]]], {e, 8}];
