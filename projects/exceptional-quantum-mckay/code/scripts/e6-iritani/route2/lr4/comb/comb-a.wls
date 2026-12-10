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
(* comb-a.wls -- agent comb, item 4, parts (1) and (2): the COMPLETE list of event conditions of the seven canonical strings and of the
   same-argument events, each margin written as a function of the obstacle positions, and its LEADING large-t form, EXACT:
     (A)  same argument of u_a, u_b:  m_ab = Im(ell_a - ell_b) - 2 pi n  (n nearest);
     (B1) obstacle O = j:n on the closed edge [A, B]:  c = Im[(O - A) conj(B - A)] (zero iff collinear) together with the foot
          f = Re[(O - A) conj(B - A)] in [0, |B - A|^2];  for obstacles whose level lies inside the edge, c = (X_B - X_A) v with
          v = Y_O - y*(X_O) the vertical offset from the line;
     (B2) turn at a non-hairpin bend:  side * T > 0,  T = Im[(V_{k+1} - V_k) conj(V_k - V_{k-1})].
   With the leading positions ell_j ~ L_j t + a_j + i b_j (+ 2 pi i n) every margin is exactly  pi (C1 t + C0)  (c, T) or
   pi (Vinf + W/(dL t + da)) (v), with C1, Vinf rational and C0, W rational combinations of log 2, log 3, log 5: the signs are
   decided EXACTLY (logSign: comparison of an integer power product with 1).  Classes: FAR (the obstacle's level is outside the
   edge: distance ~ t), SAME-LEVEL (another lift of an end obstacle: |c| ~ 2 pi |n| |dX|, distance ~ 2 pi |n|), REGULAR crossing
   (Vinf != 0), 1/t crossing (Vinf = 0, W != 0), PLATEAU partner (exponentially small distance, side fixed by the C-pair direction),
   ALL ORDERS (Vinf = W = 0: decided by the exponentially small corrections phi_j).  Turns: ~t (T1 != 0) or bounded (T1 = 0).
   Cross-checks: the strings against the tracker (e6-def.wl), the classes data (e6classes-data.m) and target's geometry table; the
   predicted crossing lift intervals and types against e6lr-geometry-table.m.  Controls: a wrong limiting argument, the sign of
   delta0 flipped, a flipped bend side.  Writes data/comb-a.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/comb/comb-lib.wl"];
Print["comb-a.wls  ", DateString[], "  ", $Version];

section["inputs: the strings of the tracker, of the classes agent and of target's table"];
Global`pkgGet[scrDir <> "/route2/vtrack/build/e6-def.wl"];
chk["my string list equals the tracker's VTDefStrings (e6-def.wl) exactly", strings === VTDefStrings];
chk["the tracker's labels equal mine", VTDefLabels === labs];
cdat = Global`pkgGet[scrDir <> "/route2/s2/classes/data/e6classes-data.m"];
toIds[bl_] := Map[{ToExpression[StringSplit[#[[1]], ":"]], #[[2]]} &, bl];
chk["the classes agent's canonical bend lists (e6classes-data.m, one piece [5/4, 20] per label) equal the tracker's",
  AllTrue[strings, Module[{c = cdat["canon"][#["label"]]}, Length[c["pieces"]] == 1 && c["pieces"][[1, 1 ;; 2]] == {5/4, 20} && toIds[c["pieces"][[1, 3]]] === #["canon"]] &]];
gt = Global`pkgGet[scrDir <> "/route2/lr/target/data/e6lr-geometry-table.m"]; gtab = gt["table"];
chk["target's geometry table has the same vertices (ids and sides) as the tracker's strings",
  AllTrue[strings, Module[{v = gtab[#["label"]]["vertices"]}, v[[All, 1]] === (idS /@ Most[vertIds[#]]) && Rest[v[[All, 6]]] === #["canon"][[All, 2]] &&
      gtab[#["label"]]["k0"] === #["k0"]] &]];
(* the model constants against the J-branches: b_j = phi_j + arg lambda*_j + 2 pi N_j *)
phiQ = {-23/6, -23/6, -23/6, -11/3, -4, -4, -11/3};             (* Im log kappa_p / pi *)
argLamQ = {1, 1, 1, 0, 0, 0, 0};                                  (* arg lambda* / pi: -1/4 -> pi *)
chk["b_j/pi = phi_j/pi + arg(lambda*_j)/pi + 2 N_j for all j (phases of conventions.md, N = (3,2,2,0,3,3,3))", bq == phiQ + argLamQ + 2 Nlift];
chk["limiting arguments: b_j = arg_lim_j mod 2 pi ((1, 3): pi/3; (1', 1''): 0; (2, 2', 2''): -5 pi/6)", AllTrue[Range[7], IntegerQ[(bq[[#]] - limArgQ[[#]])/2] &]];
chk["levels L = (42, 39, 40, 38, 46, 41, 38) are those of target-c (lambda_p . d/2) and trop", Lv === {42, 39, 40, 38, 46, 41, 38}];

(* ============================== (A) same argument ============================== *)
section["(A) same-argument margins  m_ab = Im(ell_a - ell_b) - 2 pi n, all 21 pairs"];
pairs = Subsets[Range[7], {2}];
sameArg = Table[Module[{a = pr[[1]], b = pr[[2]], D, n, m},
    D = bq[[a]] - bq[[b]]; n = Round[D/2]; m = D - 2 n;
    <|"pair" -> pr, "labels" -> labs[[pr]], "n" -> n, "mq" -> m, "class" -> If[m != 0, "bounded", "exp-small"],
      "dist" -> Min[Abs[m], 2 - Abs[m]]|>], {pr, pairs}];
Do[Print["  ", StringPadRight[StringRiffle[s["labels"], ","], 8], " Im diff -> pi (", bq[[s["pair"][[1]]]] - bq[[s["pair"][[2]]]], "), nearest 2 pi n: n = ", s["n"],
   ", leading margin ", If[s["mq"] != 0, ToString[s["mq"]] <> " pi (bounded, distance to 2 pi Z = " <> ToString[s["dist"]] <> " pi)", "0: EXPONENTIALLY SMALL"]], {s, sameArg}];
expPairs = Select[sameArg, #["class"] === "exp-small" &];
chk["the equal-limiting-argument pairs are exactly (2,2''), (2,2'), (2'',2'), (1,3), (1',1'')",
  Sort[#["pair"] & /@ expPairs] === Sort[{{1, 2}, {1, 3}, {2, 3}, {4, 7}, {5, 6}}]];
chk["every other pair has |m| >= pi/6 (bounded margin)", Min[Select[sameArg, #["class"] === "bounded" &][[All, "dist"]]] >= 1/6];
(* leading exponentially small terms Im(phi_a^(1) - phi_b^(1)) *)
lead[a_, b_] := Module[{x = Im[ComplexExpand[phi1[a, tt] - phi1[b, tt]]]}, x];
Do[Module[{a = s["pair"][[1]], b = s["pair"][[2]], ser},
   ser = Normal[Series[ComplexExpand[Im[phi1[a, -Log[dd]] - phi1[b, -Log[dd]]]] /. dd -> ee^2, {ee, 0, 5}]] /. ee -> Sqrt[dd];
   Print["  ", labs[[a]], " - ", labs[[b]], ":  Im(phi_a - phi_b) = ", ser, " + ...   (delta = e^{-t})"]], {s, expPairs}];

(* ============================== (B1) obstacles against edges ============================== *)
section["(B1) every obstacle against every edge of every string (all lifts n: outside the Im window |dY| > 2 pi at leading order)"];
phiColQ = {-23/6, -23/6, -23/6, -11/3, -4, -4, -11/3};
eOf[{j_, n_}] := bq[[j]] + 2 n - phiColQ[[j]];                   (* the q-exponent of the lift *)
classify[A_, B_, O_, idA_, idB_, idO_] := Module[{oa = diffLead[O, A], ob = diffLead[O, B], ba = diffLead[B, A], vf, cf, lam, cls, sgn, extra = <||>},
   cf = cForm[A, B, O]; vf = vForm[A, B, O];
   lam = If[vf === $Failed, None, vf["lamInf"]];
   Which[
    (* the C partner of an end vertex: same level, same a, same Im at leading order, different label *)
    (oa["dL"] == 0 && oa["da"] == {0, 0, 0} && oa["dy"] == 0) || (ob["dL"] == 0 && ob["da"] == {0, 0, 0} && ob["dy"] == 0),
    cls = "plateau"; sgn = None;
    extra = <|"at" -> If[oa["dL"] == 0 && oa["dy"] == 0, "A", "B"], "edgeDirSign" -> Sign[ba["dL"]]|>,
    (* the obstacle on the level of an end vertex (another lift of that label, or another lift of the C partner) *)
    oa["dL"] == 0 && oa["da"] == {0, 0, 0}, cls = "same-level"; sgn = Sign[oa["dy"]] Sign[ba["dL"]] If[ba["dL"] == 0, 0, 1];
    If[ba["dL"] == 0, sgn = signPiForm[0, oa["dy"] ba["da"]]]; extra = <|"at" -> "A"|>,
    ob["dL"] == 0 && ob["da"] == {0, 0, 0}, cls = "same-level"; sgn = Sign[ob["dy"]] Sign[ba["dL"]]; extra = <|"at" -> "B"|>,
    ba["dL"] == 0, cls = If[oa["dL"] < 0, "far-behind", "far-beyond"]; sgn = None,   (* the edge 5:-1 -> far: obstacles of lower level *)
    lam < 0, cls = "far-behind"; sgn = None,
    lam > 1, cls = "far-beyond"; sgn = None,
    (lam == 0 || lam == 1) && ! (idB === "far" && lam == 1), cls = "same-level-other"; sgn = None,
    True,     (* a crossing: the obstacle's level is inside the edge (or on the far end's level, just before it) *)
    (* v = Vinf + W/(dL t + da): for large t the denominator has the sign of dL (RUN 1 omitted this factor: wrong sides on inward edges) *)
    Which[vf["Vinf"] != 0, cls = "regular"; sgn = Sign[vf["Vinf"]],
     vf["Wvec"] =!= {0, 0, 0}, cls = "1/t"; sgn = logSign[vf["Wvec"]] Sign[ba["dL"]],
     True, cls = "all orders"; sgn = None]];
   Join[<|"A" -> idA, "B" -> idB, "O" -> idO, "class" -> cls, "sign" -> sgn, "C1" -> cf["C1"], "C0vec" -> cf["C0vec"],
     "Vinf" -> If[vf === $Failed, None, vf["Vinf"]], "Wvec" -> If[vf === $Failed, None, vf["Wvec"]], "lamInf" -> lam|>, extra]];
(* withStart = True keeps the start lift jo:nStart as a point (only for comparing lift intervals with target's table, which lists
   the lifts passed between regardless of the start convention; the start is NOT an obstacle of its own string) *)
b1Build[withStart_] := Flatten[Table[Module[{s = strings[[si]], ids, V, nb, out = {}},
     ids = vertIds[s]; V = vertLead[s]; nb = Length[s["canon"]];
     Do[Module[{A = V[[e]], B = V[[e + 1]], ymin, ymax, excl, cands},
        ymin = Min[A["y"], B["y"]]; ymax = Max[A["y"], B["y"]];
        excl = Cases[If[withStart, {ids[[e]], ids[[e + 1]]}, {ids[[1]], ids[[e]], ids[[e + 1]]}], {_Integer, _Integer}];
        cands = Flatten[Table[Table[{j, n}, {n, Ceiling[(ymin - 2 - bq[[j]])/2], Floor[(ymax + 2 - bq[[j]])/2]}], {j, 7}], 1];
        cands = Select[cands, ! MemberQ[excl, #] &];
        Do[AppendTo[out, Join[<|"string" -> s["label"], "edge" -> e|>, classify[A, B, ptLead[o, s["k0"]], ids[[e]], ids[[e + 1]], o]]], {o, cands}]], {e, nb + 1}];
     out], {si, 7}], 1];
b1 = b1Build[False];
Print["  (edge, obstacle) pairs inside the Im windows: ", Length[b1]];
classes = Tally[b1[[All, "class"]]];
Print["  by class: ", classes];
chk["no (edge, obstacle) pair is left unclassified or needs an exact decision that failed", FreeQ[b1[[All, "sign"]], $Failed]];
chk["no obstacle sits on the level of an end vertex with a different a (class same-level-other does not occur)", FreeQ[b1[[All, "class"]], "same-level-other"]];
allOrd = Select[b1, #["class"] === "all orders" &];
Print["  ALL-ORDERS (Vinf = W = 0): ", {#["string"], #["edge"], idS[#["A"]], idS[#["B"]], idS[#["O"]]} & /@ allOrd];
chk["exactly ONE (edge, obstacle) pair is degenerate to all orders in 1/t: T[2''], edge 1 (2:1 -> 1:0), obstacle 3:1",
  Length[allOrd] == 1 && allOrd[[1, "string"]] === "2''" && allOrd[[1, "edge"]] == 1 && allOrd[[1, "O"]] === {3, 1}];
oneT = Select[b1, #["class"] === "1/t" &];
Print["  1/t crossings (string, edge, A, B, O, sign of v, W / (pi log-vector {log2, log3, log5})):"];
Do[Print["    T[", r["string"], "] e", r["edge"], " ", idS[r["A"]], " -> ", idS[r["B"]], "  O = ", idS[r["O"]], "  v-sign ", r["sign"], "  W = pi (", r["Wvec"] . {Log[2], Log[3], Log[5]}, ")"], {r, oneT}];
Print["  number of 1/t crossings: ", Length[oneT]];
(* delta0 decides the level-42 ones: W = pi (y5 - yC) (log(4/27)/2 - log(1/4)) = -pi (y5 - yC) delta0 *)
delta0vec = avecOf[[1]] - avecOf[[5]]/2;       (* delta0 = log(1/4) - log(4/27)/2 *)
chk["delta0 = log(1/4) - log(4/27)/2 = (1/2) log(27/64) < 0, decided exactly (27 < 64)", logSign[delta0vec] == -1 && delta0vec . {Log[2], Log[3], Log[5]} == Log[27/64]/2];
lev42 = Select[oneT, #["O"][[1]] == 1 &]; far46 = Select[oneT, #["O"][[1]] == 5 &];
(* v = Y_O - y*(X_O) does not depend on the orientation of the edge: compute it on the edge oriented from the C vertex to the level-46 end *)
wC46[r_] := Module[{s = SelectFirst[strings, #["label"] === r["string"] &], A, B, Cv, Pv},
   A = ptLead[r["A"], s["k0"]]; B = ptLead[r["B"], s["k0"]]; {Cv, Pv} = If[A["L"] == 38, {A, B}, {B, A}];
   <|"yC" -> Cv["y"], "yP" -> Pv["y"], "far" -> (Pv["j"] === "far"), "W" -> vForm[Cv, Pv, ptLead[r["O"], s["k0"]]]["Wvec"], "L" -> Sort[{A["L"], B["L"]}]|>];
lev42p5 = Select[lev42, ! wC46[#]["far"] &]; lev42far = Select[lev42, wC46[#]["far"] &];
chk["every level-42 1/t crossing lies on an edge joining a level-38 (C) vertex to level 46 (a p5 vertex or the far end)", AllTrue[lev42, wC46[#]["L"] == {38, 46} &]];
chk["on the C -> p5 edges (" <> ToString[Length[lev42p5]] <> "): W = -pi (y_p5 - y_C) delta0 exactly, so the side is sign(y_p5 - y_C) (delta0 < 0)",
  AllTrue[lev42p5, wC46[#]["W"] == -(wC46[#]["yP"] - wC46[#]["yC"]) delta0vec && #["sign"] == Sign[wC46[#]["yP"] - wC46[#]["yC"]] &]];
chk["on the C -> far-end edges (" <> ToString[Length[lev42far]] <> "): W = -pi (y_far - y_C) (delta0 - log(50)/2) exactly; delta0 - log(50)/2 = (1/2) log(27/3200) < 0",
  AllTrue[lev42far, wC46[#]["W"] == -(wC46[#]["yP"] - wC46[#]["yC"]) (delta0vec - log50vec/2) && #["sign"] == Sign[wC46[#]["yP"] - wC46[#]["yC"]] &] && logSign[delta0vec - log50vec/2] == -1];
chk["every level-46 1/t crossing is on a final edge (-> far end) with W = pi (y_far - y_A) log 50, side sign(y_far - y_A)",
  AllTrue[far46, #["B"] === "far" && Module[{s = SelectFirst[strings, Function[x, x["label"] === #["string"]]]}, #["Wvec"] == (s["k0"] - ptLead[#["A"], s["k0"]]["y"]) log50vec &&
      #["sign"] == Sign[s["k0"] - ptLead[#["A"], s["k0"]]["y"]]] &]];
Print["  level-42 (delta0) crossings: ", Length[lev42], ";  level-46 far-end crossings: ", Length[far46], ";  other 1/t: ", Length[oneT] - Length[lev42] - Length[far46]];
plat = Select[b1, #["class"] === "plateau" &];
Print["  plateau partners (string, edge, A, B, O, at, edge direction): ", {#["string"], #["edge"], idS[#["A"]], idS[#["B"]], idS[#["O"]], #["at"], #["edgeDirSign"]} & /@ plat];

(* the regular crossings: sides and the lift intervals, against target's table *)
section["crossing lift intervals and types, against target's geometry table"];
crossRows = Select[b1Build[True], MemberQ[{"regular", "1/t", "all orders"}, #["class"]] &];
predTable[lab_] := Module[{s = SelectFirst[strings, #["label"] === lab &], nb, out = {}},
   nb = Length[s["canon"]];
   Table[Module[{rows = Select[crossRows, #["string"] === lab && #["edge"] == e &], js, V = vertLead[s], dir},
      dir = Sign[V[[e + 1]]["L"] - V[[e]]["L"] + If[V[[e + 1]]["j"] === "far", 1/2, 0]];
      js = Union[#["O"][[1]] & /@ rows];
      {dir, SortBy[Table[Module[{rj = Select[rows, #["O"][[1]] == j &], below, above, type},
          type = If[MemberQ[rj[[All, "class"]], "all orders"], "all orders", If[MemberQ[rj[[All, "class"]], "1/t"], "1/t", "regular"]];
          (* v < 0: obstacle below the line.  For the all-orders obstacle the side is not decided here: use the observed one (below 3:1) *)
          below = Select[rj, #["sign"] === -1 &]; above = Select[rj, #["sign"] === 1 || #["class"] === "all orders" &];
          {Lv[[j]], labs[[j]], If[below === {}, None, Max[eOf /@ below[[All, "O"]]]], If[above === {}, None, Min[eOf /@ above[[All, "O"]]]], type}], {j, js}],
        dir #[[1]] &]}], {e, nb + 1}]];
Do[Module[{p = predTable[lab], tb = gtab[lab]["crossings"], ok},
   ok = Length[p] == Length[tb] && And @@ Table[p[[e, 1]] == tb[[e, 1]] && Sort[p[[e, 2]]] === Sort[tb[[e, 2]]], {e, Length[p]}];
   If[! ok, Print["  MISMATCH T[", lab, "]: predicted ", p, "  table ", tb]];
   chk["T[" <> lab <> "]: every crossing (edge direction, level, label, lift interval e_low..e_high, type) equals target's table", ok]], {lab, labs}];
Module[{cnt = Tally[#["class"] & /@ crossRows]}, Print["  level crossings by type (per obstacle lift adjacent or not): ", cnt]];
nCrossIntervals = Total[Table[Total[Length[#[[2]]] & /@ predTable[lab]], {lab, labs}]];
Print["  crossing lift intervals in total: ", nCrossIntervals];

(* ============================== (B2) turns ============================== *)
section["(B2) the turns at the non-hairpin bends"];
turns = Flatten[Table[Module[{s = strings[[si]], ids, V, nb, out = {}},
     ids = vertIds[s]; V = vertLead[s]; nb = Length[s["canon"]];
     Do[If[ids[[k]] =!= ids[[k + 2]],
        Module[{tf = tForm[V[[k]], V[[k + 1]], V[[k + 2]]], side = s["canon"][[k, 2]], sg},
         sg = If[tf["T1"] != 0, Sign[tf["T1"]], logSign[tf["T0vec"]]];
         AppendTo[out, <|"string" -> s["label"], "bend" -> k, "at" -> ids[[k + 1]], "side" -> side, "T1" -> tf["T1"], "T0vec" -> tf["T0vec"],
           "class" -> If[tf["T1"] != 0, "~t", If[tf["T0vec"] =!= {0, 0, 0}, "bounded", "degenerate"]], "ok" -> side sg > 0|>]],
        AppendTo[out, <|"string" -> s["label"], "bend" -> k, "at" -> ids[[k + 1]], "side" -> s["canon"][[k, 2]], "class" -> "hairpin (structural, turn = pi)", "ok" -> True|>]], {k, nb}];
     out], {si, 7}], 1];
Do[Print["  T[", r["string"], "] bend ", r["bend"], " at ", idS[r["at"]], " side ", r["side"], ": ", r["class"],
   If[KeyExistsQ[r, "T1"], "  T = pi (" <> ToString[r["T1"]] <> " t + " <> ToString[r["T0vec"] . {Log[2], Log[3], Log[5]}, InputForm] <> ")", ""]], {r, turns}];
(* RUN 1 also required T1 != 0; that is false for the last bend 4:1 of 1', 1'', 3 (T = pi (5/3) log 50: bounded, positive), the
   same far-end alignment as the level-46 1/t crossings.  The condition itself is side * T > 0. *)
chk["every non-hairpin bend has side * (leading T) > 0 (exact signs)", AllTrue[turns, #["ok"] &]];
Print["  turns with T1 = 0 (bounded T): ", {#["string"], #["bend"], idS[#["at"]], #["T0vec"] . {Log[2], Log[3], Log[5]}} & /@ Select[turns, KeyExistsQ[#, "T1"] && #["T1"] == 0 &]];
chk["the bounded turns are exactly the last bends 4:1 of 1', 1'', 3 with T = pi (5/3) log 50",
  Sort[{#["string"], idS[#["at"]]} & /@ Select[turns, KeyExistsQ[#, "T1"] && #["T1"] == 0 &]] === Sort[{{"1'", "4:1"}, {"1''", "4:1"}, {"3", "4:1"}}] &&
   AllTrue[Select[turns, KeyExistsQ[#, "T1"] && #["T1"] == 0 &], #["T0vec"] == (5/3) log50vec &]];
Print["  hairpins: ", {#["string"], #["bend"], idS[#["at"]]} & /@ Select[turns, StringStartsQ[#["class"], "hairpin"] &]];
(* the time after which the leading turn has the right sign: t > -T0/T1 (T1 != 0) *)
Module[{tmax = Max[Table[If[KeyExistsQ[r, "T1"] && r["T1"] != 0, -N[r["T0vec"] . {Log[2], Log[3], Log[5]}]/r["T1"], -Infinity], {r, turns}]]},
  Print["  every leading turn with T1 != 0 has its sign for t > ", tmax, " (largest root of T1 t + T0)"]];

(* ============================== controls ============================== *)
section["controls"];
(* 1: the tabulated C limiting argument replaced by -pi/3: the predicted crossings differ from target's table *)
Module[{save = bq, diff},
  bq = ReplacePart[bq, {4 -> -11/3 - 2/3, 7 -> 7/3 - 2/3}];
  b1c = Flatten[Table[Module[{s = strings[[si]], ids, V, nb, out = {}}, ids = vertIds[s]; V = vertLead[s]; nb = Length[s["canon"]];
       Do[Module[{A = V[[e]], B = V[[e + 1]], ymin, ymax, excl, cands}, ymin = Min[A["y"], B["y"]]; ymax = Max[A["y"], B["y"]];
          excl = Cases[{ids[[1]], ids[[e]], ids[[e + 1]]}, {_Integer, _Integer}];
          cands = Select[Flatten[Table[Table[{j, n}, {n, Ceiling[(ymin - 2 - bq[[j]])/2], Floor[(ymax + 2 - bq[[j]])/2]}], {j, 7}], 1], ! MemberQ[excl, #] &];
          Do[AppendTo[out, Join[<|"string" -> s["label"], "edge" -> e|>, classify[A, B, ptLead[o, s["k0"]], ids[[e]], ids[[e + 1]], o]]], {o, cands}]], {e, nb + 1}]; out], {si, 7}], 1];
  diff = Complement[Select[b1c, MemberQ[{"regular", "1/t"}, #["class"]] &][[All, {"string", "edge", "O", "sign"}]], crossRows[[All, {"string", "edge", "O", "sign"}]]];
  bq = save;
  ctrl["with the C limiting argument pi/3 -> -pi/3 some crossing side changes (" <> ToString[Length[diff]] <> " (edge, obstacle) sides differ)", Length[diff] > 0]];
(* 2: delta0 with the wrong sign (|c_p6| = 1/2): the level-42 1/t sides on the C -> p5 edges flip; those on the C -> far edges do not,
   because they are decided by delta0 - log(50)/2, which stays negative (log(1/2) - log(4/27)/2 - log(50)/2 = (1/2) log(27/800) < 0).
   RUN 1 pre-registered "all 17 flip": ill-posed (14 flipped), for exactly this reason. *)
sideOf[r_] := Module[{s = SelectFirst[strings, #["label"] === r["string"] &], A, B},
   A = ptLead[r["A"], s["k0"]]; B = ptLead[r["B"], s["k0"]]; logSign[vForm[A, B, ptLead[r["O"], s["k0"]]]["Wvec"]] Sign[B["L"] - A["L"] + If[B["j"] === "far", 1/2, 0]]];
Module[{save = avecOf, flipP5, flipFar},
  avecOf = ReplacePart[avecOf, 1 -> {-1, 0, 0}];
  flipP5 = Count[lev42p5, _?(sideOf[#] =!= #["sign"] &)]; flipFar = Count[lev42far, _?(sideOf[#] =!= #["sign"] &)];
  avecOf = save;
  ctrl["with |c_p6| = 1/2 (delta0 > 0) all " <> ToString[Length[lev42p5]] <> " level-42 sides on C -> p5 edges flip (" <> ToString[flipP5] <> ") and none of the " <>
    ToString[Length[lev42far]] <> " on C -> far edges (" <> ToString[flipFar] <> ")", flipP5 == Length[lev42p5] && flipP5 > 0 && flipFar == 0]];
(* 2b: the far-end offset log 50 replaced by log(1/50): the level-46 far-end sides flip *)
Module[{save = log50vec, flips},
  log50vec = -log50vec;
  flips = Count[far46, _?(sideOf[#] =!= #["sign"] &)];
  log50vec = save;
  ctrl["with the far end at log(1/50) + Re ell_1' (in place of log 50) all " <> ToString[Length[far46]] <> " level-46 far-end sides flip (" <> ToString[flips] <> ")", flips == Length[far46] && flips > 0]];
(* 3: a flipped bend side violates its turn condition *)
ctrl["flipping the side of the first bend of every string with bends violates side * T > 0 there",
  AllTrue[Select[turns, KeyExistsQ[#, "T1"] && #["bend"] == 1 &], Function[r, - r["side"] If[r["T1"] != 0, Sign[r["T1"]], logSign[r["T0vec"]]] < 0]]];

Global`pkgPut[<|"note" -> "agent comb, comb-a: the event conditions and their exact leading large-t forms. (A): sameArg; (B1): b1 (every obstacle in the Im window of every edge; class far-behind / far-beyond / same-level / plateau / regular / 1/t / all orders; sign = sign of v (+1 = obstacle above the line AB, i.e. c/(X_B - X_A) > 0)); (B2): turns. Leading data in units of pi; *vec = coefficients of (log 2, log 3, log 5).",
   "sameArg" -> sameArg, "b1" -> b1, "turns" -> turns, "delta0vec" -> delta0vec, "predTable" -> Association[Table[lab -> predTable[lab], {lab, labs}]]|>,
  combDir <> "/data/comb-a.m"];
Print["  wrote data/comb-a.m"];
summaryExit[];
