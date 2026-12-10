(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* stab-c.wls -- agent stab, step C: NUMERICAL SANITY (none of this is a certificate).
   C1  the non-hairpin bends of the tracker's strings are exactly comb's 29 turns (independent recount).
   C2  asym's 210-digit truth (Newton on the torus wall system) at t = 8, 10, 12, 15, 20: for every condition and every alternative the
       TRUE normalised margin lies inside the certified interval F on the point box {t} (this exercises the whole chain: P0, psi, E, weights),
       and has the certified sign.
   C3  the sizes: the true margins of the degenerate classes and of the 1/t crossings at t = 10, 15, 20 against their leading forms, and the
       true margin against the explicit part (M00 + psi terms) of the model.
   C4  the stage-1 tracked continued logs (e6-ref.m, 12 digits) at t = 10, 15, 20: they agree with the truth, and every margin that the
       12-digit data resolve has the certified sign. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/stab/stab-lib.wl"];
Print["stab-c.wls  ", DateString[], "  ", $Version];
ca = Global`pkgGet[combDirS <> "/data/comb-a.m"]; cc = Global`pkgGet[combDirS <> "/data/comb-c.m"];
conds = buildConditions[ca, cc["rows"]];
kc[c_] := {c["kind"], c["class"]};

section["C1  the turns"];
myTurns = Flatten[Table[Module[{ids = vertIdsS[s]}, Table[If[ids[[k]] =!= ids[[k + 2]], {s["label"], k}, Nothing], {k, Length[s["canon"]]}]], {s, stringsS}], 1];
chk["the non-hairpin bends of VTDefStrings (" <> ToString[Length[myTurns]] <> ") are exactly comb's 29 turns; the hairpins are the 3 bends 4:1 between two 5:-1",
  Sort[myTurns] === Sort[Select[conds, #["kind"] === "B2" &][[All, {"string", "bend"}]] /. a_Association :> Values[a]] && Length[myTurns] == 29 &&
   Sort[Flatten[Table[Module[{ids = vertIdsS[s]}, Table[If[ids[[k]] === ids[[k + 2]], {s["label"], idStr[ids[[k + 1]]], idStr[ids[[k]]]}, Nothing], {k, Length[s["canon"]]}]], {s, stringsS}], 1]] ===
    Sort[{{"2", "4:1", "5:-1"}, {"2''", "4:1", "5:-1"}, {"2'", "4:1", "5:-1"}}]];

section["C2  asym's 210-digit truth: containment in the certified intervals and signs"];
truth = Global`pkgGet[asymDirS <> "/data/asym-truth.m"];
tells = Association[Table[t -> truthElls[truth, t], {t, Keys[truth["u"]]}]];
chk["the truth satisfies the enclosures |ell_b - ell1_b - 2 pi i N_b| <= E_b(t) at t = 8, 10, 12, 15, 20 (t0 = 8 polynomials)",
  AllTrue[Keys[tells], Function[t, AllTrue[Range[7], Abs[tells[t][[#]] - ell1Num[#, t, 180] - 2 Pi I encS["liftN"][labS[[#]]]] <= Total[KeyValueMap[#2 N[Exp[-t/2], 60]^#1 &, Epoly[8, #]]] &]]]];
trueVals = <||>;
Do[Module[{bx = boxPiece[t, t], nIn = 0, nAll = 0, bad = {}, signBad = {}},
   Do[Module[{vals = Table[Module[{F = evalF[a["nm"], bx], tv = trueF[a["nm"], tells[t], t]},
          nAll++; If[F[[1]] <= tv <= F[[2]], nIn++, AppendTo[bad, {c["id"], a["name"], N[F, 8], N[tv, 8]}]];
          {a["name"], a["sgn"], tv}], {a, c["alts"]}]},
      trueVals[{t, c["id"]}] = vals;
      (* sign: the first alternative for fixed-sign conditions; for far pairs some alternative must hold (fb < 0, fa > 0, or c != 0) *)
      If[! AnyTrue[vals, (#[[2]] == 0 && #[[3]] != 0) || (#[[2]] != 0 && Sign[#[[3]]] == #[[2]]) &], AppendTo[signBad, c["id"]]]], {c, conds}];
   chk["t = " <> ToString[t] <> ": the true normalised margin lies in the certified interval for all " <> ToString[nAll] <> " (condition, alternative) pairs", nIn == nAll];
   If[bad =!= {}, Print["   outside: ", Take[bad, UpTo[5]]]];
   chk["t = " <> ToString[t] <> ": every condition holds with the certified sign on the truth", signBad === {}];
   If[signBad =!= {}, Print["   sign: ", Take[signBad, UpTo[5]]]]], {t, Keys[tells]}];

section["C3  sizes of the margins"];
(* true margin M = w F_true, with the leading forms *)
Mtrue[c_, t_, altName_: Automatic] := Module[{a = If[altName === Automatic, c["alts"][[1]], SelectFirst[c["alts"], #["name"] === altName &]], tv},
   tv = trueF[a["nm"], tells[t], t]; tv t^a["nm"]["k"] Exp[-t/2]^a["nm"]["m"]];
byId[id_] := SelectFirst[conds, #["id"] === id &];
Do[Module[{c = byId["T[2''] e1 2:1->1:0 / 3:1"], M},
   M = Mtrue[c, t];
   Print["  t = ", t, "  all-orders crossing T[2''] e1 / 3:1:  c = ", sci[M], ",  c/(t delta) = ", N[M/(t Exp[-t]), 10], "  (leading 2 + sin(pi/12) = ", N[2 + Sin[Pi/12], 10],
    "),  distance to the line c/|B - A| = ", N[M/Abs[tells[t][[1]] - tells[t][[2]] + 2 Pi I (0 - 1)] Exp[t], 8], " e^{-t}"]], {t, {10, 15, 20}}];
Do[Module[{rows = Select[conds, #["class"] === "exp-small" &]},
   Print["  t = ", t, "  same argument (exp. small) m = Im(ell_a - ell_b) - 2 pi n: ", Map[{StringDrop[#["id"], 4], sci[Mtrue[#, t]]} &, rows]]], {t, {10, 15, 20}}];
Print["  leading forms: (2,2'') (1 + sin(pi/12)/2) delta = ", Table[sci[(1 + Sin[Pi/12]/2) Exp[-t]], {t, {10, 15, 20}}], ";  (2,2') delta^2 = ", Table[sci[Exp[-2 t]], {t, {10, 15, 20}}],
  ";  (1,3) 4 sin(pi/8) e^{-t/2} = ", Table[sci[4 Sin[Pi/8] Exp[-t/2]], {t, {10, 15, 20}}], ";  (1',1'') (3/2) sin(pi/12) delta = ", Table[sci[(3/2) Sin[Pi/12] Exp[-t]], {t, {10, 15, 20}}]];
(* plateau: c / (4 e^{-t/2} |B - A|) = sin of the angle between the C-pair direction and the edge *)
Module[{rows = Select[conds, #["class"] === "plateau" &]},
  Do[Print["  t = ", t, "  plateau: c e^{t/2}/4 over the 32 pairs: min |.| ", N[Min[Abs[Mtrue[#, t] Exp[t/2]/4] & /@ rows], 6], ", max ", N[Max[Abs[Mtrue[#, t] Exp[t/2]/4] & /@ rows], 6],
     ";  all signs as certified: ", AllTrue[rows, Sign[Mtrue[#, t]] == #["alts"][[1, "sgn"]] &]], {t, {10, 15, 20}}]];
Module[{rows = Select[conds, #["class"] === "1/t" &]},
  Do[Print["  t = ", t, "  1/t crossings: c = pi C0 + O(t e^{-t/2}); min |c| ", N[Min[Abs[Mtrue[#, t]] & /@ rows], 6], ", c/(pi C0) in ",
     N[MinMax[Table[Mtrue[r, t]/(r["alts"][[1, "nm", "M00"]][[1]] /. {pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]}), {r, rows}]], 6]], {t, {10, 15, 20}}]];
(* the true margin against the explicit model (M00 + psi terms, without theta): relative deviation, fixed-sign conditions *)
Do[Module[{bx = boxPiece[t, t], devs},
   devs = Table[Module[{a = c["alts"][[1]], p, tv}, p = evalFp[a["nm"], bx]; tv = trueF[a["nm"], tells[t], t];
      Abs[tv - (p[[1, 1]] + p[[1, 2]])/2]/Abs[tv]], {c, Select[conds, Length[#["alts"]] == 1 &]}];
   Print["  t = ", t, ": |true - explicit model|/|true| over the fixed-sign conditions: max ", sci[Max[devs]], ", median ", sci[Median[devs]]]], {t, {10, 15, 20}}];
(* against comb's leading affine forms pi (C1 t + C0) (crossings, same level) and pi (T1 t + T0) (turns) *)
Do[Module[{rows = Select[conds, MemberQ[{"regular", "same-level", "~t"}, #["class"]] &], rat},
   rat = Table[Mtrue[c, t]/(Total[MapIndexed[#1 t^(#2[[1]] - 1) &, c["alts"][[1, "nm", "M00"]]]] /. {pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]}), {c, rows}];
   Print["  t = ", t, ": true margin / leading affine form (regular, same-level crossings; turns ~t), ", Length[rows], " conditions: min ", N[Min[rat], 8], ", max ", N[Max[rat], 8]]], {t, {10, 15, 20}}];

section["C4  the stage-1 tracked continued logs (e6-ref.m, 12 digits)"];
ref = Global`pkgGet[scrDirS <> "/route2/vtrack/build/data/e6-ref.m"];
Do[Module[{row = SelectFirst[ref, Abs[#[[1]] - t] < 10^-9 &, None], ellR, dev, res, nRes = 0, nOk = 0, badR = {}},
   If[row === None, Print["  t = ", t, ": no reference row"]; Continue[]];
   ellR = row[[2 ;; 8]] + I row[[9 ;; 15]];
   (* the 12-digit data padded to 40 digits, so that the difference is an ordinary number (not a zero-accuracy one) *)
   dev = Max[Abs[SetPrecision[ellR, 40] - SetPrecision[tells[t], 40]]];
   chk["t = " <> ToString[t] <> ": the stage-1 continued logs equal the truth's (same lifts) to " <> sci[dev] <> " (< 10^-6)", dev < 10^-6];
   (* margins from the 12-digit track: resolvable when |M| > 10^4 x (the propagated 10^-11 relative error) *)
   Do[Module[{a = c["alts"][[1]], nm, rules, M, scale},
      nm = a["nm"];
      rules = Join[Flatten[Table[Module[{d = SetPrecision[ellR[[j]], 12] - (levS[j] t + avecS[j] . Log[{2, 3, 5}] + I Pi yS[j])}, {xx[j] -> Re[d], yy[j] -> Im[d]}], {j, 7}]],
        {tt -> t, pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]}];
      M = nm["expr"] /. rules;
      scale = 10^-11 (60 t)^If[MemberQ[{"ImProd", "ReProd"}, nm["type"]], 2, 1];
      If[Abs[M] > 10^4 scale, nRes++; If[a["sgn"] == 0 || Sign[M] == a["sgn"], nOk++, AppendTo[badR, c["id"]]]]], {c, conds}];
   chk["t = " <> ToString[t] <> ": every margin resolved by the 12-digit track (" <> ToString[nRes] <> " of " <> ToString[Length[conds]] <> ") has the certified sign", nOk == nRes && badR === {}];
   If[badR =!= {}, Print["   ", Take[badR, UpTo[5]]]]], {t, {10, 15, 20}}];
summaryExit[];
