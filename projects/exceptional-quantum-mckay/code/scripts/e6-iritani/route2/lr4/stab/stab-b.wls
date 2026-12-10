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
(* stab-b.wls [TSTAR] [T1] -- agent stab, step B: THE CERTIFICATE of the stability theorem.
   For every condition (comb's 676 (edge, obstacle) pairs, 29 turns, 21 same-argument pairs (two margins each), 21 level-order pairs)
   the normalised margin F = M/(t^k s^m) is evaluated in outward-rounded rational interval arithmetic on
     - a cover of [TSTAR, T1] by pieces [ta, tb] (unit grid, bisected up to 10 times where needed): box (1/t, e^{-t/2}, t e^{-t/2}) in
       [1/tb, 1/ta] x [e^{-tb/2}, e^{-ta/2}] x [ta e^{-tb/2}, tb e^{-ta/2}];
     - the tail box of ALL t >= T1: [0, 1/T1] x [0, e^{-T1/2}] x [0, T1 e^{-T1/2}]  (t e^{-t/2} decreases for t >= 2);
   with the positions ell_b = P0_b + psi_b + theta_b, |theta_b| <= E_b (asym: the t0 = 5 polynomials on pieces with ta < 8, the t0 = 8
   ones for ta >= 8 and on the tail).  A condition is certified when the sign of F is certified (the tabulated sign; for a (B1) pair whose
   obstacle level lies outside the edge ("far"), any of: foot behind f < 0, foot beyond f > |B - A|^2, or c != 0) on every piece and on the tail.
   Also: the Im-window lemma (every obstacle outside comb's windows stays off the edge), the margin-to-error ratios (explicit part of F
   against the enclosure-error part), the binding conditions, and CONTROLS (flipped signs, psi omitted, E inflated, a wrong lift, a gap).
   Writes data/stab-cert.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/stab/stab-lib.wl"];
argsB = Rest[$ScriptCommandLine];
tStar = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
T1 = If[Length[argsB] >= 2, ToExpression[argsB[[2]]], 20];
Print["stab-b.wls  ", DateString[], "  ", $Version, "   t* = ", tStar, ",  T1 = ", T1];
chk["t* >= 5 (asym's enclosures hold for t >= 5), T1 >= 8 (tail uses the t0 = 8 polynomials) and T1 >= 2 (t e^{-t/2} decreasing), t*, T1 integers",
  IntegerQ[tStar] && IntegerQ[T1] && tStar >= 5 && T1 >= 8 && T1 > tStar];

section["B0  the conditions"];
ca = Global`pkgGet[combDirS <> "/data/comb-a.m"]; cc = Global`pkgGet[combDirS <> "/data/comb-c.m"];
chk["my enumeration of the (edge, obstacle) pairs in the Im windows equals comb's table (as sets)",
  Sort[enumB1[]] === Sort[Map[{#["string"], #["edge"], #["A"], #["B"], #["O"]} &, ca["b1"]]]];
conds = buildConditions[ca, cc["rows"]];
kc[c_] := {c["kind"], c["class"]};
Print["  ", Length[conds], " conditions: ", Tally[kc /@ conds]];
chk["every margin decomposes exactly (M00 + t A + B + Q) with an admissible weight", AllTrue[Flatten[conds[[All, "alts"]]], #["nm"]["ok"] &]];

section["B1  the Im-window lemma: sup_{t >= t*} |ell_j - P0_j| < pi/2 for every label"];
(* all t >= t*: (1/t, s, t s) in [0, 1/t*] x [0, e^{-t*/2}] x [0, t* e^{-t*/2}]; E from the t0 = 5 polynomials (valid for t >= 5) *)
bxAll = mkBoxData[{0, upB[1/tStar]}, {0, expNegUp[tStar/2]}, {0, upB[tStar expNegUp[tStar/2]]}, 5, {tStar, Infinity}];
dBar = Table[cAbsUp[psiHat[bxAll, j, 0]] + ehat[bxAll, j, 0], {j, 7}];
Print["  sup |d_j| <= ", Table[labS[[j]] -> sci[dBar[[j]]], {j, 7}]];
chk["every |d_j| = |psi_j + theta_j| < pi/2 for all t >= t*: an obstacle whose leading Im lies more than 2 pi outside the Im range of an edge (comb's window) cannot touch the edge (its Im stays > pi away)",
  Max[dBar] < ivPi[[1]]/2];

section["B2  the cover of [t*, T1] and the tail [T1, infinity)"];
grid = Range[tStar, T1];
tb0 = AbsoluteTime[];
res = Table[certifyCond[c, grid, T1, 10], {c, conds}];
Print["  certification time ", Round[AbsoluteTime[] - tb0, 0.1], " s;  distinct piece boxes built: ", Length[DownValues[boxPiece]] - 1];
nFailPieces = Total[Length /@ res[[All, "fails"]]];
chk["every condition is certified on every piece of the cover of [t*, T1] (" <> ToString[Total[Length /@ res[[All, "pieces"]]]] <> " pieces in total; failed pieces: " <> ToString[nFailPieces] <> ")", nFailPieces == 0];
If[nFailPieces > 0, Module[{bad = Select[Transpose[{conds, res}], #[[2, "fails"]] =!= {} &]},
   Print["  FAILED: ", Take[Map[{#[[1, "id"]], N[#[[2, "fails"]], 6]} &, bad], UpTo[20]]];
   Print["  largest t with a failed piece: ", N[Max[Flatten[res[[All, "fails"]][[All, All, 2]]]]]]]];
chk["for every condition the certified pieces tile [t*, T1] exactly", AllTrue[res, tilesQ[#["pieces"], tStar, T1] &]];
chk["every condition is certified on the tail box (all t >= T1)", AllTrue[res, #["tail"]["ok"] &]];
If[! AllTrue[res, #["tail"]["ok"] &], Print["  tail FAILED: ", Pick[conds[[All, "id"]], ! #["tail"]["ok"] & /@ res]]];
(* the certified sign is the tabulated one everywhere (fixed-sign conditions); for the far pairs, which alternative was used *)
fixedQ[c_] := c["alts"][[1, "sgn"]] != 0 && Length[c["alts"]] == 1;
chk["every fixed-sign condition has the tabulated sign (comb's signs: crossing sides, plateau sides, turn sides, same-argument signs; level order) on every piece and on the tail",
  AllTrue[Transpose[{conds, res}], ! fixedQ[#[[1]]] || (AllTrue[#[[2, "pieces"]][[All, 6]], Function[x, x == #[[1, "alts", 1, "sgn"]]]] && #[[2, "tail", "sgn"]] == #[[1, "alts", 1, "sgn"]]) &]];
Print["  far pairs: alternative used (pieces): ", Tally[Flatten[Pick[res[[All, "pieces"]], ! fixedQ[#] & /@ conds][[All, All, 5]]]],
  ";  on the tail: ", Tally[Pick[res[[All, "tail", "alt"]], ! fixedQ[#] & /@ conds]]];
(* summaries per class *)
Print["  per class: #conditions, pieces (min, max), max bisection depth, min certified lower bound of sgn F over the cover (where), min on the tail:"];
Do[Module[{sel = Select[Transpose[{conds, res}], kc[#[[1]]] === k &], lbs, mn},
   lbs = Flatten[Table[Map[{#[[4]], x[[1, "id"]], #[[1]], #[[2]]} &, x[[2, "pieces"]]], {x, sel}], 1];
   mn = First[SortBy[lbs, First]];
   Print["    ", StringPadRight[StringRiffle[k, " "], 30], StringPadLeft[ToString[Length[sel]], 4], "   pieces ", MinMax[Length /@ sel[[All, 2, "pieces"]]],
    "  depth <= ", Max[Flatten[sel[[All, 2, "pieces"]][[All, All, 3]]]], "   min lb ", sci[mn[[1]]], " (", mn[[2]], ", t in [", N[mn[[3]]], ", ", N[mn[[4]]], "])",
    "   tail min ", sci[Min[sel[[All, 2, "tail", "lb"]]]]]], {k, Union[kc /@ conds]}];
bis = Select[Transpose[{conds, res}], Max[#[[2, "pieces"]][[All, 3]]] > 0 &];
Print["  conditions that needed bisection: ", Length[bis], If[bis =!= {}, ": " <> ToString[Take[Map[{#[[1, "id"]], Max[#[[2, "pieces"]][[All, 3]]]} &, bis], UpTo[20]]], ""]];

section["B3  margin against the enclosure error: R / (explicit part), worst over the cover and the tail"];
(* for the alternative used on each piece: F = explicit part (M00 and the psi terms, interval), R = bound of the theta terms *)
ratioOf[c_, piece_] := Module[{a = SelectFirst[c["alts"], #["name"] === piece[[5]] &], p, lbE},
   p = evalFp[a["nm"], boxPiece[piece[[1]], piece[[2]]]]; lbE = lbSigned[p[[1]], piece[[6]]];
   If[lbE > 0, p[[2]]/lbE, Infinity]];
ratioTail[c_, tl_] := Module[{a = SelectFirst[c["alts"], #["name"] === tl["alt"] &], p, lbE},
   p = evalFp[a["nm"], boxTail[T1]]; lbE = lbSigned[p[[1]], tl["sgn"]]; If[lbE > 0, p[[2]]/lbE, Infinity]];
ratios = Table[Module[{c = conds[[i]], r = res[[i]], rs},
    rs = Map[{ratioOf[c, #], #[[1]], #[[2]]} &, r["pieces"]];
    <|"worst" -> First[SortBy[rs, -First[#] &]], "tail" -> ratioTail[c, r["tail"]]|>], {i, Length[conds]}];
Do[Module[{idx = Flatten[Position[kc /@ conds, k]], w},
   w = First[SortBy[idx, -ratios[[#, "worst", 1]] &]];
   Print["    ", StringPadRight[StringRiffle[k, " "], 30], " max R/explicit over the cover ", sci[ratios[[w, "worst", 1]]], " (", conds[[w, "id"]], ", t in [", N[ratios[[w, "worst", 2]]], ", ",
    N[ratios[[w, "worst", 3]]], "]);  on the tail ", sci[Max[ratios[[idx, "tail"]]]]]], {k, Union[kc /@ conds]}];
worstAll = First[SortBy[Range[Length[conds]], -ratios[[#, "worst", 1]] &]];
Print["  BINDING (largest error-to-margin ratio over [t*, oo)): ", conds[[worstAll, "id"]], " (", conds[[worstAll, "class"]], "), ratio ", sci[ratios[[worstAll, "worst", 1]]],
  " on t in [", N[ratios[[worstAll, "worst", 2]]], ", ", N[ratios[[worstAll, "worst", 3]]], "]"];
chk["the enclosure errors are strictly smaller than the explicit margins everywhere (every ratio R/explicit < 1)", Max[ratios[[All, "worst", 1]]] < 1 && Max[ratios[[All, "tail"]]] < 1];
(* the smallest normalised margins on the first piece [t*, t*+1] *)
first = Table[Module[{p = SelectFirst[res[[i, "pieces"]], #[[1]] == tStar &]}, {p[[4]], conds[[i, "id"]], conds[[i, "class"]]}], {i, Length[conds]}];
Print["  the 8 smallest certified lower bounds of sgn F on the first piece: ", Map[{sci[#[[1]]], #[[2]], #[[3]]} &, Take[SortBy[first, First], 8]]];

section["B4  controls (each must be detected)"];
bx1 = boxPiece[tStar, tStar + 1]; bxT = boxTail[T1];
flipC[c_] := Join[c, <|"alts" -> Map[Join[#, <|"sgn" -> -#["sgn"]|>] &, c["alts"]]|>];
fixedConds = Select[conds, fixedQ];
Module[{nOk1 = Count[fixedConds, _?(certOnBox[flipC[#], bx1]["ok"] &)], nOkT = Count[fixedConds, _?(certOnBox[flipC[#], bxT]["ok"] &)]},
  ctrl["every one of the " <> ToString[Length[fixedConds]] <> " fixed-sign conditions with its sign FLIPPED is refused on [t*, t*+1] (" <> ToString[nOk1] <> " accepted) and on the tail (" <> ToString[nOkT] <> " accepted)",
   nOk1 == 0 && nOkT == 0]];
Module[{bx0 = Join[bx1, <|"H" -> ConstantArray[cZero, 7]|>], degen, nOk},
  degen = Select[conds, MemberQ[{"plateau", "all orders", "exp-small", "C pair"}, #["class"]] &];
  nOk = Count[degen, _?(certOnBox[#, bx0]["ok"] &)];
  ctrl["with psi omitted (leading positions + enclosure errors only) none of the " <> ToString[Length[degen]] <> " degenerate conditions (32 plateau, all orders, 5 exp-small, C pair) is certified (" <> ToString[nOk] <> ")",
   Length[degen] == 39 && nOk == 0]];
Module[{bxE = Join[bx1, <|"Ehat" -> Map[If[NumberQ[#], 100 #, #] &, bx1["Ehat"], {2}]|>], bad},
  bad = Select[conds, ! certOnBox[#, bxE]["ok"] &];
  Print["    with E x 100 on [t*, t*+1] not certified: ", Length[bad], " (", Tally[kc /@ bad], ")"];
  ctrl["with every enclosure radius E_b multiplied by 100 some conditions are no longer certified on [t*, t*+1] (the enclosure errors are really used)", Length[bad] > 0]];
Module[{sub, bad},
  yS[2] = combYval = yS[2] + 2;        (* the lift of label 2'' shifted by one: ell_2'' + 2 pi i *)
  sub = Select[buildConditions[ca, cc["rows"]], (KeyExistsQ[#, "pair"] && MemberQ[#["pair"], 2]) || Lookup[#, "string", ""] === "2''" &];
  yS[2] =.;
  bad = Select[sub, ! (certOnBox[#, bx1]["ok"] && certOnBox[#, bxT]["ok"]) &];
  Print["    wrong lift of 2'': ", Length[bad], " of ", Length[sub], " affected conditions refused, e.g. ", Take[bad[[All, "id"]], UpTo[4]]];
  ctrl["with the lift of 2'' shifted by one (N = 3 instead of 2) conditions of T[2''] and of the pairs containing 2'' are refused", Length[bad] > 0]];
chk["yS restored after the lift control", yS[2] == 7/6];
Module[{p = res[[1, "pieces"]]},
  ctrl["the tiling test detects a gap (one piece removed from a cover)", tilesQ[p, tStar, T1] && ! tilesQ[Delete[p, Ceiling[Length[p]/2]], tStar, T1]]];

section["B5  data"];
Global`pkgPut[<|"note" -> "agent stab: certificate of the stability theorem (item 4). For every condition: the pieces {ta, tb, bisection depth, certified lower bound of sgn F (N), alternative, sign} covering [tStar, T1] and the tail box (all t >= T1). F = M/(t^k s^m), s = e^{-t/2}; positions from asym's enclosures (t0 = 5 polys for ta < 8, t0 = 8 polys otherwise). Far (B1) pairs: alternative fb (foot behind), fa (foot beyond) or c (off the line).",
   "tStar" -> tStar, "T1" -> T1, "dBar" -> N[dBar, 10],
   "conditions" -> Table[<|"id" -> conds[[i, "id"]], "kind" -> conds[[i, "kind"]], "class" -> conds[[i, "class"]],
      "weights" -> Map[#["name"] -> {#["nm"]["k"], #["nm"]["m"]} &, conds[[i, "alts"]]], "sign" -> conds[[i, "alts", 1, "sgn"]],
      "pieces" -> Map[{#[[1]], #[[2]], #[[3]], N[#[[4]], 12], #[[5]], #[[6]]} &, res[[i, "pieces"]]], "tail" -> Join[res[[i, "tail"]], <|"lb" -> N[res[[i, "tail", "lb"]], 12]|>],
      "maxErrRatio" -> N[ratios[[i, "worst", 1]], 6], "tailErrRatio" -> N[ratios[[i, "tail"]], 6]|>, {i, Length[conds]}]|>,
  stabDir <> "/data/stab-cert-t" <> ToString[tStar] <> "-T" <> ToString[T1] <> ".m"];
Print["  wrote data/stab-cert-t", tStar, "-T", T1, ".m"];
summaryExit[];
