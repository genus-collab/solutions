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
(* verify4-a.wls [T1] -- agent verify4 (item 4, adversarial verification): an INDEPENDENT certificate of the stability conditions for
   all t >= 5, including the pairs (edge, the string's own start lift) that the tracker, the classes construction and comb/stab omit.
   Uses only: VTDefStrings (e6-def.wl), target's geometry table (expected signs), agent asym's enclosure polynomials (E_j) and the item-1
   data (levels, phases, lambda*, c_b, lifts) typed in verify4-lib.wl.  comb-a.m / comb-c.m / stab's certificate are read ONLY to compare.
   Cover: [5, T1] by pieces of length 1/2 (bisected up to 4 times where needed) + the tail box of all t >= T1 (default T1 = 12).
   Writes data/verify4-a-T<T1>.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/verify/verify4-lib.wl"];
argsV = Rest[$ScriptCommandLine];
T1 = If[Length[argsV] >= 1, ToExpression[argsV[[1]]], 12];
Print["verify4-a.wls  ", DateString[], "  ", $Version, "   T1 = ", T1];

(* ============================== A0 library sanity (numerical, NOT certificates) ============================== *)
section["A0  library sanity (numerical containment; not certificates)"];
inQ[x_Interval, v_] := Min[x] <= v <= Max[x];
cInQ[{a_, b_}, z_] := inQ[a, Re[z]] && inQ[b, Im[z]];
chk["pi, log 2, log 3, log 5 enclosures contain the 100-digit values and have width < 2^-190",
  inQ[piIv, N[Pi, 100]] && inQ[lg2Iv, N[Log[2], 100]] && inQ[lg3Iv, N[Log[3], 100]] && inQ[lg5Iv, N[Log[5], 100]] &&
   Max[Max[#] - Min[#] & /@ {piIv, lg2Iv, lg3Iv, lg5Iv}] < 2^-190];
chk["e^{i pi q} enclosures (exact radicals) contain the 100-digit values for q = 1/12, 1/8, 1/6, 7/24, 1/2, 25/24",
  AllTrue[{1/12, 1/8, 1/6, 7/24, 1/2, 25/24}, cInQ[phaseIv[#], N[Exp[I Pi #], 100]] &]];
chk["e^{-x} enclosures contain the 100-digit values (x = 5/2, 6, 10)", AllTrue[{5/2, 6, 10}, inQ[expNegIv[#], N[Exp[-#], 100]] &]];
chk["g(z) = Log(1 + z)/z enclosure contains the value at z = (1/10)(1 + 2 i)/3", cInQ[gIv[cR[(1 + 2 I)/30]], N[Log[1 + (1 + 2 I)/30]/((1 + 2 I)/30), 100]]];
psiNum[j_, t_] := Module[{s = Exp[-t/2], Q, r, c},
   Q = Table[Exp[I Pi marks[[k]]/12] Exp[-ddv[[k]] t], {k, 6}]; r = Exp[I Pi/8] s;
   c = cPoly[[j]] /. {Qs[k_] :> Q[[k]], rr -> r};
   N[Log[1 + c] + If[isC[[j]], 2 Log[1 + sigC[[j]] r], 0], 100]];
chk["H_j(s) enclosures contain psi_j/s^{o_j} at t = 10 (point box) for all seven labels",
  AllTrue[Range[7], Function[j, Module[{sI = Interval[{Min[expNegIv[5]], Max[expNegIv[5]]}]}, cInQ[Hfun[j, sI], psiNum[j, 10]/N[Exp[-5], 100]^oo[[j]]]]]]];

(* ============================== A1 data checks ============================== *)
section["A1  data: item-1 constants against asym's file; target's vertices"];
chk["levels, phases, lifts, first corrections c_b and o_b agree with asym's enclosure file",
  Lv == (encA["level"] /@ labs) && phaseQ == ((encA["phase"] /@ labs)/Pi) && liftN == (encA["liftN"] /@ labs) &&
   AllTrue[Range[7], Expand[cPoly[[#]] - (encA["c"][labs[[#]]] /. Qv[k_] :> Qs[k])] === 0 &] && oo == {8, 2, 4, 1, 6, 2, 1}];
chk["log lambda* of asym's file = my (a_j + i pi arg_j) at the arm corners, 2 Log(1 + sigma r) at C",
  AllTrue[Range[7], Function[j, If[isC[[j]], encA["logLambdaStar"][labs[[j]]] === 2 Log[1 + sigC[[j]] rr],
      FullSimplify[encA["logLambdaStar"][labs[[j]]] - (avec[[j]] . Log[{2, 3, 5}] + I Pi argQ[[j]])] === 0]]]];
Global`pkgGet[v4Scr <> "/route2/vtrack/build/e6-def.wl"];
strs = VTDefStrings;
idsOf[s_] := Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]], {"far"}];
idStr[{j_, n_}] := ToString[j] <> ":" <> ToString[n]; idStr["far"] = "far";
gt = Global`pkgGet[v4Scr <> "/route2/lr/target/data/e6lr-geometry-table.m"]; gtab = gt["table"];
expoOf[{j_, n_}] := yv[[j]] + 2 n - phaseQ[[j]];              (* target's q-exponent (Im - phi_col)/pi, phi_col = Im log kappa *)
chk["target's vertex lists = VTDefStrings (ids, labels, levels, q-exponents = y + 2n - phase/pi, bend sides)",
  AllTrue[strs, Function[s, Module[{v = gtab[s["label"]]["vertices"], ids = Most[idsOf[s]]},
     v[[All, 1]] === (idStr /@ ids) && v[[All, 2]] === (labs[[#[[1]]]] & /@ ids) && v[[All, 3]] === (Lv[[#[[1]]]] & /@ ids) &&
      v[[All, 5]] === (expoOf /@ ids) && Rest[v[[All, 6]]] === s["canon"][[All, 2]] && gtab[s["label"]]["k0"] === s["k0"]]]]];

(* ============================== A2 enumeration ============================== *)
section["A2  my enumeration of the (edge, obstacle) pairs (Im window: leading Im within 2 pi of the edge's), WITH the own start"];
pairs = Flatten[Table[Module[{ids = idsOf[s], k0 = s["k0"], nb = Length[s["canon"]], st = {s["jo"], s["nStart"]}},
     Table[Module[{A = ids[[e]], B = ids[[e + 1]], ymin, ymax, cands},
       {ymin, ymax} = MinMax[{leadOf[A, k0][[3]], leadOf[B, k0][[3]]}];
       cands = Flatten[Table[{j, n}, {j, 7}, {n, Ceiling[(ymin - 2 - yv[[j]])/2], Floor[(ymax + 2 - yv[[j]])/2]}], 1];
       cands = Select[cands, # =!= A && # =!= B &];
       Map[<|"string" -> s["label"], "k0" -> k0, "edge" -> e, "A" -> A, "B" -> B, "O" -> #, "start" -> (# === st)|> &, cands]], {e, nb + 1}]], {s, strs}], 2];
classify[p_] := Module[{k0 = p["k0"], lA, lB, lO, sOA, sBA, sOB},
   lA = leadOf[p["A"], k0]; lB = leadOf[p["B"], k0]; lO = leadOf[p["O"], k0];
   sOA = lexSign[{lO[[1]] - lA[[1]], lO[[2]] - lA[[2]]}]; sBA = lexSign[{lB[[1]] - lA[[1]], lB[[2]] - lA[[2]]}]; sOB = lexSign[{lO[[1]] - lB[[1]], lO[[2]] - lB[[2]]}];
   Which[sBA == 0, "degenerate edge",
    sOA == 0, If[lO[[3]] == lA[[3]], "plateau@A", "same-level@A"],
    sOB == 0, If[lO[[3]] == lB[[3]], "plateau@B", "same-level@B"],
    sOA == sBA && sOB == -sBA, "crossing",
    sOA == -sBA, "far-behind",
    True, "far-beyond"]];
dirOf[p_] := Module[{lA = leadOf[p["A"], p["k0"]], lB = leadOf[p["B"], p["k0"]]}, lexSign[{lB[[1]] - lA[[1]], lB[[2]] - lA[[2]]}]];
pairs = Map[Append[#, "cls" -> classify[#]] &, pairs];
Print["  pairs: ", Length[pairs], ";  by class: ", Tally[pairs[[All, "cls"]]]];
startPairs = Select[pairs, #["start"] &];
Print["  pairs whose obstacle is the string's OWN START lift (edges not ending at it): ", Length[startPairs], ";  by class: ", Tally[startPairs[[All, "cls"]]]];
Do[Print["    T[", p["string"], "] e", p["edge"], " ", idStr[p["A"]], " -> ", idStr[p["B"]], "  O = ", idStr[p["O"]], " (start)  ", p["cls"]], {p, startPairs}];
chk["no degenerate edge (every edge has distinct leading Re at its ends)", FreeQ[pairs[[All, "cls"]], "degenerate edge"]];
ca = Global`pkgGet[v4Scr <> "/route2/lr4/comb/data/comb-a.m"];
combSet = Sort[Map[{#["string"], #["edge"], #["A"], #["B"], #["O"]} &, ca["b1"]]];
mySetNoStart = Sort[Map[{#["string"], #["edge"], #["A"], #["B"], #["O"]} &, Select[pairs, ! #["start"] &]]];
chk["my pairs WITHOUT the start lifts = comb's 676 pairs (as sets); the start pairs are exactly the difference",
  mySetNoStart === combSet && Length[combSet] == 676];
(* class names comparison *)
combCls = Association[Map[{#["string"], #["edge"], #["O"]} -> #["class"] &, ca["b1"]]];
myCls2comb[c_] := Switch[c, "plateau@A" | "plateau@B", "plateau", "same-level@A" | "same-level@B", "same-level", "crossing", "crossing", _, c];
chk["my classes agree with comb's (crossing = regular, 1/t or all orders)",
  AllTrue[Select[pairs, ! #["start"] &], Function[p, Module[{cc = combCls[{p["string"], p["edge"], p["O"]}]},
     If[myCls2comb[p["cls"]] === "crossing", MemberQ[{"regular", "1/t", "all orders"}, cc], myCls2comb[p["cls"]] === cc]]]]];

(* ============================== A3 expected signs from target's table ============================== *)
section["A3  expected signs of c = Im[(O - A) conj(B - A)] read from target's table (crossing lift intervals, plateau sides)"];
tgtCross[p_] := Module[{cr = gtab[p["string"]]["crossings"][[p["edge"]]], jO = p["O"][[1]], ent, ex},
   ent = Select[cr[[2]], #[[2]] === labs[[jO]] &];
   If[Length[ent] != 1, Return[<|"ok" -> False, "why" -> "no unique entry"|>]];
   ex = expoOf[p["O"]];
   <|"ok" -> True, "dir" -> cr[[1]], "lev" -> ent[[1, 1]], "type" -> ent[[1, 5]],
     "sgn" -> Which[ex >= ent[[1, 4]], cr[[1]], ex <= ent[[1, 3]], -cr[[1]], True, 0]|>];
tgtPlat[p_] := Module[{pl = gtab[p["string"]]["plateau"], atA = p["cls"] === "plateau@A", V, ent},
   V = If[atA, p["A"], p["B"]];
   ent = Select[pl, #[[1]] === idStr[V] && #[[2]] === idStr[p["O"]] &];
   If[Length[ent] != 1, 0, If[atA, ent[[1, 4]], ent[[1, 3]]]]];
sameLevelSign[p_] := Module[{yO = leadOf[p["O"], p["k0"]][[3]], yE = leadOf[If[p["cls"] === "same-level@A", p["A"], p["B"]], p["k0"]][[3]]}, Sign[yO - yE] dirOf[p]];
expSign[p_] := Switch[p["cls"],
   "crossing", tgtCross[p]["sgn"],
   "plateau@A" | "plateau@B", tgtPlat[p],
   "same-level@A" | "same-level@B", sameLevelSign[p],
   _, 0];
expTab = Association[Map[{#["string"], #["edge"], #["O"]} -> expSign[#] &, pairs]];       (* frozen before any control *)
crossPairs = Select[pairs, #["cls"] === "crossing" &];
chk["every crossing pair has a unique target entry with the obstacle's level, the target's edge direction equals the leading direction, and a definite side",
  AllTrue[crossPairs, Module[{tc = tgtCross[#]}, tc["ok"] && tc["lev"] == Lv[[#["O"][[1]]]] && tc["dir"] == dirOf[#] && tc["sgn"] != 0] &]];
(* every target crossing entry is matched by my crossing pairs (same labels per edge) *)
chk["for every string and edge, the labels of target's crossing entries = the labels of my crossing pairs",
  AllTrue[strs, Function[s, AllTrue[Range[Length[s["canon"]] + 1], Function[e,
      Sort[gtab[s["label"]]["crossings"][[e, 2]][[All, 2]]] === Sort[Union[labs[[#["O"][[1]]]] & /@ Select[crossPairs, #["string"] === s["label"] && #["edge"] == e &]]]]]]]];
platPairs = Select[pairs, StringStartsQ[#["cls"], "plateau"] &];
chk["every plateau pair has a side in target's plateau list (" <> ToString[Length[platPairs]] <> " pairs; target lists " <>
   ToString[Total[Table[Length[gtab[s["label"]]["plateau"]] 2 - Count[gtab[s["label"]]["plateau"][[All, 3]], None], {s, strs}]]] <> " sides)",
  AllTrue[platPairs, tgtPlat[#] != 0 &] && Length[platPairs] == Total[Table[Length[gtab[s["label"]]["plateau"]] 2 - Count[gtab[s["label"]]["plateau"][[All, 3]], None], {s, strs}]]];
cc = Global`pkgGet[v4Scr <> "/route2/lr4/comb/data/comb-c.m"];
combSgn = Association[Map[{#["string"], #["edge"], #["O"]} -> #["sgn"] &, Select[cc["rows"], #["kind"] === "B1" && KeyExistsQ[#, "sgn"] &]]];
cmpPairs = Select[pairs, ! #["start"] && expSign[#] != 0 &];
mism = Select[cmpPairs, combSgn[{#["string"], #["edge"], #["O"]}] =!= expSign[#] &];
chk["my expected signs (target's table / leading form) = comb-c's certified signs on all " <> ToString[Length[cmpPairs]] <> " common crossing, plateau and same-level pairs (mismatches: " <> ToString[Length[mism]] <> ")",
  mism === {}];
If[mism =!= {}, Print["  MISMATCHES: ", Take[{#["string"], #["edge"], #["O"], #["cls"], expSign[#], combSgn[{#["string"], #["edge"], #["O"]}]} & /@ mism, UpTo[20]]]];
Print["  start pairs with a target-tabulated side (crossing type): ", {"T[" <> #["string"] <> "] e" <> ToString[#["edge"]], idStr[#["O"]], tgtCross[#]["type"], "side " <> ToString[expSign[#]]} & /@ Select[startPairs, #["cls"] === "crossing" &]];

(* ============================== A4 conditions ============================== *)
section["A4  the conditions: (B1) all pairs, (B2) non-hairpin turns, (A) same argument (m and 2 pi - |m|), (B0) level order"];
alt[name_, expr_, sgn_] := Module[{cf = compileF[expr]}, <|"name" -> name, "sgn" -> sgn, "cf" -> cf, "F" -> cf["F"]|>];
conds = {};
Do[Module[{k0 = p["k0"], PA, PB, PO, alts, cl = p["cls"]},
   PA = posS[p["A"], k0]; PB = posS[p["B"], k0]; PO = posS[p["O"], k0];
   alts = If[StringStartsQ[cl, "far"],
     {alt["fb", Re[(PO - PA) Conjugate[PB - PA]], -1], alt["fa", Re[(PO - PB) Conjugate[PB - PA]], 1], alt["c", Im[(PO - PA) Conjugate[PB - PA]], 0]},
     {alt["c", Im[(PO - PA) Conjugate[PB - PA]], expSign[p]]}];
   AppendTo[conds, <|"kind" -> "B1", "class" -> cl, "start" -> p["start"], "id" -> "T[" <> p["string"] <> "] e" <> ToString[p["edge"]] <> " " <> idStr[p["A"]] <> "->" <> idStr[p["B"]] <> " / " <> idStr[p["O"]],
     "string" -> p["string"], "edge" -> p["edge"], "O" -> p["O"], "alts" -> alts|>]], {p, pairs}];
turns = Flatten[Table[Module[{ids = idsOf[s], nb = Length[s["canon"]]},
     Table[If[ids[[k]] =!= ids[[k + 2]], <|"string" -> s["label"], "k0" -> s["k0"], "bend" -> k, "P" -> ids[[k]], "V" -> ids[[k + 1]], "N" -> ids[[k + 2]], "side" -> s["canon"][[k, 2]]|>, Nothing], {k, nb}]], {s, strs}], 1];
hairpins = Flatten[Table[Module[{ids = idsOf[s], nb = Length[s["canon"]]}, Table[If[ids[[k]] === ids[[k + 2]], {s["label"], k, idStr[ids[[k + 1]]]}, Nothing], {k, nb}]], {s, strs}], 1];
Print["  non-hairpin turns: ", Length[turns], ";  hairpins (structural, turn exactly pi): ", hairpins];
chk["29 non-hairpin turns and 3 hairpins (4:1 between two visits of 5:-1 in T[2], T[2''], T[2'])", Length[turns] == 29 && Length[hairpins] == 3];
Do[Module[{PP = posS[r["P"], r["k0"]], PV = posS[r["V"], r["k0"]], PN = posS[r["N"], r["k0"]]},
   AppendTo[conds, <|"kind" -> "B2", "class" -> "turn", "start" -> False, "id" -> "T[" <> r["string"] <> "] bend " <> ToString[r["bend"]] <> " at " <> idStr[r["V"]],
     "alts" -> {alt["T", Im[(PN - PV) Conjugate[PV - PP]], r["side"]]}|>]], {r, turns}];
(* (A): the sign of the exponentially small pairs is chosen from the truth at t = 10 (numerical choice only; certified below) *)
truth = Global`pkgGet[v4Scr <> "/route2/lr4/asym/data/asym-truth.m"];
ell1Num[j_, t_] := Module[{s = Exp[-t/2], r = Exp[I Pi/8] Exp[-t/2]},
   N[Lv[[j]] t + I Pi phaseQ[[j]] + If[isC[[j]], 2 Log[1 + sigC[[j]] r], avec[[j]] . Log[{2, 3, 5}] + I Pi argQ[[j]]] +
     Log[1 + (cPoly[[j]] /. {Qs[k_] :> Exp[I Pi marks[[k]]/12] Exp[-ddv[[k]] t], rr -> r})], 200]];
truthElls[t_] := Table[Module[{e1 = ell1Num[j, t]}, e1 + 2 Pi I liftN[[j]] + Log[truth["u"][t][[j]] Exp[-e1]]], {j, 7}];
ell10 = truthElls[10];
Do[Module[{Pa = posS[{a, 0}, 0], Pb = posS[{b, 0}, 0], yd = yv[[a]] - yv[[b]], n, mq, sg},
   n = Round[yd/2]; mq = yd - 2 n;
   sg = If[mq != 0, Sign[mq], Sign[N[Im[ell10[[a]] - ell10[[b]]] - 2 Pi n, 50]]];
   AppendTo[conds, <|"kind" -> "A", "class" -> If[mq != 0, "bounded", "exp-small"], "start" -> False, "id" -> "arg " <> labs[[a]] <> "," <> labs[[b]] <> " (m)",
     "alts" -> {alt["m", Im[Pa - Pb] - 2 pp n, sg]}|>];
   AppendTo[conds, <|"kind" -> "A", "class" -> If[mq != 0, "bounded (2pi side)", "exp-small (2pi side)"], "start" -> False, "id" -> "arg " <> labs[[a]] <> "," <> labs[[b]] <> " (2pi - |m|)",
     "alts" -> {alt["mu", 2 pp - sg (Im[Pa - Pb] - 2 pp n), 1]}|>]], {a, 7}, {b, a + 1, 7}];
Do[Module[{sg = If[Lv[[i]] == Lv[[j]], If[{i, j} == {4, 7}, 1, Abort[]], Sign[Lv[[i]] - Lv[[j]]]]},
   AppendTo[conds, <|"kind" -> "B0", "class" -> If[Lv[[i]] == Lv[[j]], "C pair", "levels"], "start" -> False, "id" -> "Re " <> labs[[i]] <> " - " <> labs[[j]],
     "alts" -> {alt["lev", Re[posS[{i, 0}, 0] - posS[{j, 0}, 0]], sg]}|>]], {i, 7}, {j, i + 1, 7}];
kc[c_] := {c["kind"], c["class"]};
Print["  ", Length[conds], " conditions: ", Tally[kc /@ conds]];
chk["every margin compiles to an admissible normalised polynomial F(u, s, v, pi, logs, D) (no negative power of s, no t left)",
  AllTrue[Flatten[conds[[All, "alts"]]], #["cf"]["ok"] &]];
chk["every fixed-sign condition has a definite expected sign (target's table, leading form, or the truth for the exp-small pairs)",
  AllTrue[conds, Length[#["alts"]] > 1 || #["alts"][[1, "sgn"]] != 0 &]];
Print["  weights (k, m) used: ", Tally[Flatten[Map[{#["cf"]["k"], #["cf"]["m"]} &, conds[[All, "alts"]], {2}], 1]]];

(* ============================== A5 the Im-window lemma ============================== *)
section["A5  Im-window lemma: sup_{t >= 5} |d_j| (d_j = ell_j - L_j t - a_j - i pi y_j) and the window gap"];
bxAll = mkBox[Interval[{0, up[1/5]}], Interval[{0, Max[expNegIv[5/2]]}], Interval[{0, up[5 Max[expNegIv[5/2]]]}], 5];
dSup = Table[Module[{sH = Max[expNegIv[5/2]]^oo[[j]]}, up[sH cAbsUp[{dxS[[j]], dyS[[j]]} /. bxAll["rules"]]]], {j, 7}];
Print["  sup |d_j| <= ", Table[labs[[j]] -> ScientificForm[N[dSup[[j]], 4]], {j, 7}]];
(* excluded lifts have leading Im at least (2 + 1/6) pi outside the edge's leading Im range: check this, then gap >= (13/6) pi - 2 max sup|d| > 0 *)
minOut = Min[Flatten[Table[Module[{ids = idsOf[s], k0 = s["k0"]}, Table[Module[{ymin, ymax},
       {ymin, ymax} = MinMax[{leadOf[ids[[e]], k0][[3]], leadOf[ids[[e + 1]], k0][[3]]}];
       Table[Module[{nlo = Ceiling[(ymin - 2 - yv[[j]])/2], nhi = Floor[(ymax + 2 - yv[[j]])/2]},
         Min[ymin - (yv[[j]] + 2 (nlo - 1)), (yv[[j]] + 2 (nhi + 1)) - ymax]], {j, 7}]], {e, Length[ids] - 1}]], {s, strs}]]];
chk["every lift outside my windows has leading Im at least (13/6) pi outside the edge's leading Im range (min = " <> ToString[minOut] <> " pi), and (13/6) pi - 2 max_j sup|d_j| > 0 (certified)",
  minOut >= 13/6 && Min[piIv] 13/6 - 2 Max[dSup] > 0];

(* ============================== A6 the cover ============================== *)
section["A6  certification on the cover of [5, T1] (pieces 1/2, bisection <= 4) and on the tail box t >= T1"];
certOnBox[cond_, bx_] := Catch[Module[{best = <|"ok" -> False, "lb" -> -Infinity, "alt" -> None, "sgn" -> 0|>},
    Do[Module[{F = evalF[a["F"], bx], sg, lb},
       sg = If[a["sgn"] == 0, Which[Min[F] > 0, 1, Max[F] < 0, -1, True, 0], a["sgn"]];
       lb = If[sg == 0, -Infinity, lbS[F, sg]];
       If[lb > 0, Throw[<|"ok" -> True, "lb" -> lb, "alt" -> a["name"], "sgn" -> sg|>]];
       If[lb > best["lb"], best = <|"ok" -> False, "lb" -> lb, "alt" -> a["name"], "sgn" -> sg|>]], {a, cond["alts"]}];
    best]];
certifyCond[cond_, grid_, T1_, maxD_] := Module[{pieces = {}, fails = {}, rec, tail},
   rec[ta_, tb_, d_] := Module[{r = certOnBox[cond, boxPiece[ta, tb]]},
      If[r["ok"], AppendTo[pieces, {ta, tb, d, r["lb"], r["alt"], r["sgn"]}],
       If[d < maxD, rec[ta, (ta + tb)/2, d + 1]; rec[(ta + tb)/2, tb, d + 1], AppendTo[fails, {ta, tb, d, r["lb"]}]]]];
   Do[rec[grid[[i]], grid[[i + 1]], 0], {i, Length[grid] - 1}];
   tail = certOnBox[cond, boxTail[T1]];
   <|"pieces" -> SortBy[pieces, First], "fails" -> fails, "tail" -> tail|>];
tilesQ[pc_, a_, b_] := pc =!= {} && pc[[1, 1]] == a && pc[[-1, 2]] == b && AllTrue[Range[Length[pc] - 1], pc[[#, 2]] == pc[[# + 1, 1]] &];
grid = Range[5, T1, 1/2];
tc0 = AbsoluteTime[];
res = Table[certifyCond[c, grid, T1, 4], {c, conds}];
Print["  certification time ", Round[AbsoluteTime[] - tc0, 0.1], " s"];
nFailP = Total[Length /@ res[[All, "fails"]]];
chk["every condition is certified on every piece of [5, " <> ToString[T1] <> "] (" <> ToString[Total[Length /@ res[[All, "pieces"]]]] <> " pieces; failed pieces " <> ToString[nFailP] <> ")", nFailP == 0];
If[nFailP > 0, Print["  FAILED: ", Take[Map[{#[[1, "id"]], N[#[[2, "fails"]], 5]} &, Select[Transpose[{conds, res}], #[[2, "fails"]] =!= {} &]], UpTo[25]]]];
chk["for every condition the certified pieces tile [5, T1] exactly", AllTrue[res, tilesQ[#["pieces"], 5, T1] &]];
chk["every condition is certified on the tail box (all t >= T1)", AllTrue[res, #["tail"]["ok"] &]];
If[! AllTrue[res, #["tail"]["ok"] &], Print["  TAIL FAILED: ", Pick[conds[[All, "id"]], ! #["tail"]["ok"] & /@ res]]];
Print["  per class: #, max bisection depth, min certified lower bound of sgn F over the cover (where), min on the tail:"];
Do[Module[{sel = Select[Transpose[{conds, res}], kc[#[[1]]] === k &], lbs, mn},
   lbs = Flatten[Table[Map[{#[[4]], x[[1, "id"]], #[[1]], #[[2]]} &, x[[2, "pieces"]]], {x, sel}], 1];
   If[lbs =!= {}, mn = First[SortBy[lbs, First]];
    Print["    ", StringPadRight[StringRiffle[k, " "], 26], StringPadLeft[ToString[Length[sel]], 4], "  depth ", Max[Flatten[sel[[All, 2, "pieces"]][[All, All, 3]]]],
     "  min lb ", ScientificForm[N[mn[[1]], 4]], " (", mn[[2]], ", t in [", N[mn[[3]]], ", ", N[mn[[4]]], "])  tail ", ScientificForm[N[Min[sel[[All, 2, "tail", "lb"]]], 4]]]]], {k, Union[kc /@ conds]}];
Print["  the start-lift pairs: ", Map[{#[[1, "id"]], #[[1, "class"]], "min lb " <> ToString[N[Min[#[[2, "pieces"]][[All, 4]]], 4]], "tail " <> ToString[N[#[[2, "tail", "lb"]], 4]]} &,
   Select[Transpose[{conds, res}], #[[1, "start"]] &]]];
chk["the start-lift pairs are certified on every piece and on the tail (" <> ToString[Count[conds, _?(#["start"] &)]] <> " pairs)",
  AllTrue[Select[Transpose[{conds, res}], #[[1, "start"]] &], #[[2, "fails"]] === {} && #[[2, "tail", "ok"]] &]];

(* ============================== A7 numerical sanity: the truth lies in my box intervals ============================== *)
section["A7  numerical sanity (NOT a certificate): the true normalised margins (asym's 210-digit truth) lie in my box intervals and have the certified sign"];
Module[{bad = {}, nChk = 0},
  Do[Module[{ells = If[t == 10, ell10, truthElls[t]], s = Exp[-t/2], bx = If[t < T1, boxPiece[t, t + 1/2], boxTail[T1]], rules},
     rules = Join[{uu -> 1/t, ss -> s, vv -> t s, pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]},
       Flatten[Table[Module[{d = ells[[j]] - (Lv[[j]] t + avec[[j]] . Log[{2, 3, 5}] + I Pi yv[[j]])}, {dxS[[j]] -> Re[d]/s^oo[[j]], dyS[[j]] -> Im[d]/s^oo[[j]]}], {j, 7}]]];
     Do[Module[{c = conds[[i]], a, Ftrue, Fiv},
        Do[Ftrue = N[a["F"] /. rules, 60]; Fiv = evalF[a["F"], bx]; nChk++;
         If[! (Min[Fiv] <= Ftrue <= Max[Fiv]) || (a["sgn"] != 0 && Length[c["alts"]] == 1 && a["sgn"] Ftrue <= 0), AppendTo[bad, {t, c["id"], a["name"], Ftrue, N[{Min[Fiv], Max[Fiv]}]}]], {a, c["alts"]}]], {i, Length[conds]}]], {t, {8, 10, 12, 15, 20}}];
  chk["at t = 8, 10, 12, 15, 20 all " <> ToString[nChk] <> " true normalised margins lie in my certified box intervals, fixed-sign ones with the expected sign", bad === {}];
  If[bad =!= {}, Print["  BAD: ", Take[bad, UpTo[10]]]]];

(* ============================== A8 controls ============================== *)
section["A8  controls (each must be detected)"];
bx1 = boxPiece[5, 11/2]; bxT = boxTail[T1];
fixedQ[c_] := Length[c["alts"]] == 1 && c["alts"][[1, "sgn"]] != 0;
flipC[c_] := Join[c, <|"alts" -> Map[Join[#, <|"sgn" -> -#["sgn"]|>] &, c["alts"]]|>];
fixedConds = Select[conds, fixedQ];
Module[{n1 = Count[fixedConds, _?(certOnBox[flipC[#], bx1]["ok"] &)], nT = Count[fixedConds, _?(certOnBox[flipC[#], bxT]["ok"] &)]},
  ctrl["all " <> ToString[Length[fixedConds]] <> " fixed-sign conditions with the sign FLIPPED are refused on [5, 11/2] (" <> ToString[n1] <> " accepted) and on the tail (" <> ToString[nT] <> " accepted)", n1 == 0 && nT == 0]];
Module[{bx0 = mkBox[bx1["rules"][[1, 2]], bx1["s"], bx1["rules"][[3, 2]], 5, "NoPsi" -> True], degen, nOk},
  degen = Select[conds, MemberQ[{"plateau@A", "plateau@B", "exp-small", "C pair"}, #["class"]] || StringContainsQ[#["id"], "2:1->1:0 / 3:1"] &];
  nOk = Count[degen, _?(certOnBox[#, bx0]["ok"] &)];
  ctrl["with psi omitted (D = enclosure error only) none of the " <> ToString[Length[degen]] <> " degenerate conditions (plateau, all-orders crossing, exp-small pairs, C pair) is certified on [5, 11/2] (" <> ToString[nOk] <> ")",
   Length[degen] == 39 && nOk == 0]];
Module[{save = cPoly, bxW, sel, nBad},
  cPoly[[2]] = Qs[1]/2 + 2 Qs[2];                              (* the first correction of 2'' with the WRONG sign *)
  Clear[cTerms]; cTerms[j_] := cTerms[j] = Map[{#[[1, 1 ;; 6]] . (2 ddv) + #[[1, 7]], #[[2]], #[[1, 1 ;; 6]] . marks/12 + #[[1, 7]]/8} &, CoefficientRules[Expand[cPoly[[j]]], Join[Array[Qs, 6], {rr}]]];
  bxW = mkBox[bx1["rules"][[1, 2]], bx1["s"], bx1["rules"][[3, 2]], 5];
  sel = Select[conds, StringContainsQ[#["id"], "2:1->1:0 / 3:1"] || MemberQ[{"arg 2,2'' (m)", "arg 2'',2' (m)"}, #["id"]] &];
  nBad = Count[sel, _?(! certOnBox[#, bxW]["ok"] &)];
  cPoly = save; Clear[cTerms]; cTerms[j_] := cTerms[j] = Map[{#[[1, 1 ;; 6]] . (2 ddv) + #[[1, 7]], #[[2]], #[[1, 1 ;; 6]] . marks/12 + #[[1, 7]]/8} &, CoefficientRules[Expand[cPoly[[j]]], Join[Array[Qs, 6], {rr}]]];
  ctrl["with the first correction of 2'' of the wrong sign (+Q1/2 + 2Q2) the all-orders crossing and the pairs (2, 2''), (2'', 2') are refused on [5, 11/2] (" <> ToString[nBad] <> " of " <> ToString[Length[sel]] <> ")", Length[sel] == 3 && nBad == 3]];
Module[{save = yv, sub, bad},
  yv[[2]] += 2;                                              (* the lift of 2'' shifted by one *)
  sub = Select[pairs, #["string"] === "2''" || #["O"][[1]] == 2 &];
  bad = Count[sub, _?(Function[p, Module[{PA = posS[p["A"], p["k0"]], PB = posS[p["B"], p["k0"]], PO = posS[p["O"], p["k0"]], cf, F},
        If[StringStartsQ[p["cls"], "far"], False,
         cf = compileF[Im[(PO - PA) Conjugate[PB - PA]]]; F = evalF[cf["F"], bx1]; ! (lbS[F, expTab[{p["string"], p["edge"], p["O"]}]] > 0)]]])];
  yv = save;
  ctrl["with the lift of 2'' shifted by one, some (edge, obstacle) sides involving 2'' are refused (" <> ToString[bad] <> " of " <> ToString[Length[sub]] <> ")", bad > 0]];
chk["yv restored", yv == phaseQ + argQ + 2 liftN];
Module[{p = res[[1, "pieces"]]}, ctrl["the tiling test detects a removed piece", tilesQ[p, 5, T1] && ! tilesQ[Delete[p, Ceiling[Length[p]/2]], 5, T1]]];

(* ============================== A9 comparison with stab ============================== *)
section["A9  comparison with agent stab's certificate (data only)"];
st = Global`pkgGet[v4Scr <> "/route2/lr4/stab/data/stab-cert-t5-T20.m"];
stSign = Association[Map[#["id"] -> #["sign"] &, st["conditions"]]];
myFixed = Association[Map[#["id"] -> #["alts"][[1, "sgn"]] &, Select[conds, fixedQ[#] && #["kind"] =!= "A" &]]];
common = Intersection[Keys[stSign], Keys[myFixed]];
Print["  stab conditions ", Length[st["conditions"]], ";  mine ", Length[conds], ";  fixed-sign ids in common (B1, B2, B0) ", Length[common]];
chk["on the common fixed-sign conditions my certified signs = stab's", AllTrue[common, stSign[#] == myFixed[#] &]];
chk["my conditions not in stab's list are exactly the start-lift pairs (plus nothing else among B1/B2/B0)",
  Sort[Complement[Keys[Association[Map[#["id"] -> 1 &, Select[conds, #["kind"] =!= "A" &]]]], Keys[stSign]]] === Sort[Select[conds, #["start"] &][[All, "id"]]]];

Global`pkgPut[<|"note" -> "agent verify4, verify4-a: independent certificate of the item-4 stability conditions for t >= 5 (cover [5, T1] + tail), including the (edge, own start) pairs.",
   "T1" -> T1, "conditions" -> Table[<|"id" -> conds[[i, "id"]], "kind" -> conds[[i, "kind"]], "class" -> conds[[i, "class"]], "start" -> conds[[i, "start"]],
      "sign" -> conds[[i, "alts", 1, "sgn"]], "weights" -> Map[#["name"] -> {#["cf"]["k"], #["cf"]["m"]} &, conds[[i, "alts"]]],
      "pieces" -> Map[{#[[1]], #[[2]], #[[3]], N[#[[4]], 8], #[[5]], #[[6]]} &, res[[i, "pieces"]]], "tail" -> Join[res[[i, "tail"]], <|"lb" -> N[res[[i, "tail", "lb"]], 8]|>]|>, {i, Length[conds]}],
   "startPairs" -> Map[{#["string"], #["edge"], #["A"], #["B"], #["O"], #["cls"], expSign[#]} &, startPairs], "dSup" -> N[dSup, 8]|>,
  v4Dir <> "/data/verify4-a-T" <> ToString[T1] <> ".m"];
Print["  wrote data/verify4-a-T", T1, ".m"];
summaryExit[];
