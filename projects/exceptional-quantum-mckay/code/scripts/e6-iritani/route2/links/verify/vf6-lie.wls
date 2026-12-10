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
(* vf6-lie.wls -- agent verify, link F6, part 2: R(Q) from the orbifold-point data, re-derived with my own code.
   L1  own E6 data from the Cartan matrix (roots by reflection closure, highest root = marks, orbits of the fundamental weights).
   L2  the family line at t = 0: Y_i(X'_k + u v) = Y_i(xi) (i != 3), Y_3(xi) - Y_3(X'_k + u v) = (-1)^k (e^{6u} + e^{-6u}), exact in
       Q(zeta_72)[e^u], k = 0..11.
   L3  Phi_*(k) (exact), orthogonal kA1; the in/out sheets omega_-+ of the mu-ray in W.omega_1 (unique); g = prod s_beta: g v = -v,
       g X'_k = X'_k on T, g omega_- = omega_+; m_beta = -<omega_-, beta>; sum m <beta, v> = 2.  (the hypotheses of the
       Picard-Lefschetz lemma written out in the report).
   L4  LABELS BY EXACT FIRST-ORDER SLOPES at every X'_k (not only at the reference points): local Chevalley chart, Cramer's rule in
       Z[zeta_72]; the exact leading coefficient (-1)^r P0 prod a_l = 2916 (2 Lambda0)^(7-r) at every ray; each slope lies in exactly one
       certified ball V_b(0) of start.m (the tracker's labels) and misses the others by > 1.
   L5  R[k, b] = m_beta sign<beta, v> Q^(k - k0(b)); compare with the R of items 1-5 (e6lr-target.m); det; op's table.
   L6  end to end: R . M(C_derived of item 3) = A^{-1}_pred(B) of Part K (exact, symbolic).
   Controls must be detected. *)
t00 = AbsoluteTime[];
SP = Global`pkgSP <> "/";
FO = SP <> "route2/vtrack/final-out/"; OUT = SP <> "route2/links/verify/";
npass = 0; nfail = 0; nctl = 0; nctlDet = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, detected_, info_: ""] := (nctl++; If[TrueQ[detected], nctlDet++; Print["CONTROL detected:     ", name, "  ", info], nfail++; Print["FAIL CONTROL NOT detected: ", name, "  ", info]]);
tm[] := ToString[Round[AbsoluteTime[] - t00, 0.1]] <> " s";
ts[x_] := ToString[x, InputForm];

(* ---------------- L1 ---------------- *)
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];
cart = "Cart" /. gd; marksGD = "marks" /. gd; posGD = "posRoots" /. gd;
reflR[b_, j_] := b - (cart . b)[[j]] UnitVector[6, j];
orbitOf[v0_] := Module[{seen = {v0}, front = {v0}, new},
   While[front =!= {}, new = Complement[Union[Flatten[Table[reflR[#, j] & /@ front, {j, 6}], 1]], seen]; seen = Union[seen, new]; front = new]; seen];
roots = orbitOf[UnitVector[6, 1]]; pos = Select[roots, AllTrue[#, # >= 0 &] &];
theta = First[MaximalBy[pos, Total]];
chk["L1 own roots: 72 by reflection closure, 36 positive = the group data's posRoots; highest root = marks (1,2,3,2,1,2); Cartan symmetric, node 3 trivalent",
  Length[roots] == 72 && Sort[pos] === Sort[posGD] && theta === marksGD === {1, 2, 3, 2, 1, 2} && cart === Transpose[cart] && Count[cart[[3]], -1] == 3];
marks = theta; fw = Inverse[cart]; orbs = orbitOf /@ fw;
chk["L1 orbit sizes of the fundamental weights (27, 216, 720, 216, 27, 72)", Length /@ orbs === {27, 216, 720, 216, 27, 72}];
vR = {0, -1, 0, -1, 0, -1}; xv = cart . vR; dd = {1, 1, 1, 2, 3, 4};
chk["L1 v = -(alpha_2 + alpha_4 + alpha_6): x-coordinates (1,-2,3,-2,1,-2), (v, v) = 6", xv === {1, -2, 3, -2, 1, -2} && vR . cart . vR == 6];
qxi = -marks/24; qk[k_] := (-marks + (2 k + 1) xv)/24;    (* x/(2 pi i) *)
phi72 = Cyclotomic[72, z];
red[p_] := PolynomialRemainder[Expand[p], phi72, z];
zp[e_] := z^Mod[e, 72];
expo[i_, q_] := Module[{e = 72 (orbs[[i]] . q)}, If[! AllTrue[e, IntegerQ], Print["non-integral exponent"]; Abort[]]; e];

(* ---------------- L2: the family line at t = 0 ---------------- *)
Yline[i_, q_] := red[Total[zp /@ expo[i, q] E^(orbs[[i]] . xv + 20)]];
Ypt[i_, q_] := red[Total[zp /@ expo[i, q]]];
Yxi = Table[Ypt[i, qxi], {i, 6}];
lineOK[k_, sgn_] := And @@ Table[If[i == 3, red[E^20 Yxi[[3]] - Yline[3, qk[k]] - sgn (-1)^k (E^26 + E^14)] === 0, red[Yline[i, qk[k]] - E^20 Yxi[[i]]] === 0], {i, 6}];
chk["L2 exact: Y_i(X'_k + u v) = Y_i(xi) for i != 3 and Y_3(xi) - Y_3(X'_k + u v) = (-1)^k (e^{6u} + e^{-6u}), all k = 0..11 (Q(zeta_72)[e^u])",
  AllTrue[Range[0, 11], lineOK[#, 1] &]];
ctl["L2-c the same with the sign of Lambda reversed (Lambda = Y_3(X') - Y_3(X))", ! lineOK[0, -1]];
Print["  (", tm[], ")"];

(* ---------------- L3: Phi_*, sheets, m ---------------- *)
phiStar[k_] := Select[pos, IntegerQ[# . qk[k]] &];
sheet[k_, orb_, s_] := Select[orb, # . xv == s && IntegerQ[# . qk[k] - k/12] &];
sR[b_][l_] := l - (l . cart . b) b;
rayData[k_, orb_] := Module[{ph = phiStar[k], wp = sheet[k, orb, 1], wm = sheet[k, orb, -1], g, m},
   g = Composition @@ (sR /@ ph);
   m = If[Length[wm] == 1, -(wm[[1]] . cart . #) & /@ ph, None];
   <|"k" -> k, "phi" -> ph, "wp" -> wp, "wm" -> wm, "m" -> m, "pairV" -> (# . xv & /@ ph),
     "orth" -> AllTrue[Subsets[ph, {2}], #[[1]] . cart . #[[2]] == 0 &], "gv" -> g[vR] === -vR,
     "gfix" -> AllTrue[ph, IntegerQ[# . qk[k]] &],
     "gw" -> (Length[wm] == 1 && Length[wp] == 1 && g[wm[[1]]] === wp[[1]]),
     "sumMbeta" -> If[m === None, None, m . ph === wp[[1]] - wm[[1]]], "sumMv" -> If[m === None, None, m . (# . xv & /@ ph)]|>];
rd = Table[rayData[k, orbs[[1]]], {k, 0, 11}];
chk["L3 Phi_*(k): 4 mutually orthogonal positive roots for even k (4A1 over +2), 3 for odd k (3A1 over -2), k = 0..11",
  AllTrue[rd, Length[#["phi"]] == If[EvenQ[#["k"]], 4, 3] && #["orth"] &]];
chk["L3 the mu-ray sheets: exactly one omega_+ (resp. omega_-) in W.omega_1 with <omega, v> = +1 (-1) and e^{<omega, X'_k>} = e^{i pi k/6}, every k",
  AllTrue[rd, Length[#["wp"]] == 1 && Length[#["wm"]] == 1 &]];
chk["L3 g = prod_{beta in Phi_*(k)} s_beta: g v = -v (v in the span of Phi_*(k)), g fixes X'_k on T, g omega_- = omega_+, every k",
  AllTrue[rd, #["gv"] && #["gfix"] && #["gw"] &]];
chk["L3 m_beta = -<omega_-, beta> in {-1, 0, 1}; sum m_beta beta = omega_+ - omega_-; sum m_beta <beta, v> = 2 (the t = 0 sum rule), every k",
  AllTrue[rd, SubsetQ[{-1, 0, 1}, #["m"]] && #["sumMbeta"] && #["sumMv"] == 2 &], ts[rd[[1 ;; 7, "m"]]]];
chk["L3 <beta, v> != 0 for every beta with m_beta != 0 (the sign normalisation is defined)", AllTrue[rd, AllTrue[Pick[#["pairV"], Unitize[#["m"]], 1], # != 0 &] &]];
Print["  (", tm[], ")"];

(* ---------------- L4: labels by exact first-order slopes ---------------- *)
st = Global`pkgGet[FO <> "results/start.m"]; th = Global`pkgGet[FO <> "results/start-theory.m"];
V0 = st["slopes"];                                         (* certified V_b(0), label order 2, 2'', 2', 1, 1', 1'', 3 *)
vtL = {"2", "2''", "2'", "1", "1'", "1''", "3"};
Ypd = Table[red[Total[(orbs[[i]] . dd) (zp /@ expo[i, qxi])]], {i, 6}];   (* d/dt Y_i(X(t)) at t = 0 *)
e3 = UnitVector[6, 3];
toN[p_] := N[p /. z -> Exp[2 Pi I/72], 150];
replCol[M_, l_, col_] := Transpose[ReplacePart[Transpose[M], l -> col]];
localModel[k_, phOverride_: None] := Module[{q = qk[k], ph, r, F, J, dJ, nums, dens, P0, L0 = 2 (-1)^k, target, leadOK, sl},
   ph = If[phOverride === None, phiStar[k], phOverride]; r = Length[ph];
   F = NullSpace[ph];
   J = Table[Join[Table[red[Total[(1/8) ((orbs[[i]] . cart . ph[[l]])^2) (zp /@ expo[i, q])]], {l, r}],
       Table[red[Total[(orbs[[i]] . F[[mm]]) (zp /@ expo[i, q])]], {mm, Length[F]}]], {i, 6}];
   dJ = red[Det[J]];
   nums = Table[red[Det[replCol[J, l, Ypd]]], {l, r}];
   dens = Table[red[Det[replCol[J, l, e3]]], {l, r}];
   P0 = Fold[red[#1 #2] &, 1, (1 - zp[72 (# . q)]) & /@ Select[roots, ! IntegerQ[# . q] &]];
   target = 2916 (2 L0)^(7 - r);
   leadOK = red[Fold[red[#1 #2] &, P0, dens] - target Fold[red[#1 #2] &, 1, ConstantArray[dJ, r]]] === 0;
   sl = Table[toN[nums[[l]]]/toN[dens[[l]]], {l, r}];
   <|"phi" -> ph, "slopes" -> sl, "leadOK" -> leadOK, "detJ0" -> (dJ === 0), "P0" -> P0, "dens" -> dens, "dJ" -> dJ|>];
lm = Table[localModel[k], {k, 0, 11}];
Print["  local models at the 12 ray points done (", tm[], ")"];
chk["L4 exact: det J != 0 and the edge-polynomial leading coefficient (-1)^r P0 prod a_l = 2916 (2 Lambda0)^(7-r) (186624 / 746496) at EVERY ray point X'_k, k = 0..11",
  AllTrue[lm, #["leadOK"] && ! #["detJ0"] &]];
Module[{lmBad = lm[[1]]},
  ctl["L4-c the leading-coefficient identity with the target + 1", red[Fold[red[#1 #2] &, lmBad["P0"], lmBad["dens"]] - (186624 + 1) Fold[red[#1 #2] &, 1, ConstantArray[lmBad["dJ"], 4]]] =!= 0]];
clusterOf[k_] := If[EvenQ[k], {4, 5, 6, 7}, {1, 2, 3}];
(* label of a slope s at ray k: the unique certified ball of the cluster containing it (with 1e-100 numerical slack), all others missed by > 1 *)
labelOf[k_, s_, V_] := Module[{inBall = Select[clusterOf[k], Abs[s - V[[#, 1]]] <= V[[#, 2]] + 10^-100 &], far},
   far = AllTrue[Complement[clusterOf[k], inBall], Abs[s - V[[#, 1]]] > 1 &];
   If[Length[inBall] == 1 && far, inBall[[1]], $Failed]];
labs = Table[labelOf[k, #, V0] & /@ lm[[k + 1, "slopes"]], {k, 0, 11}];
chk["L4 every exact slope at every ray lies in exactly one certified ball V_b(0) of its cluster (start.m) and misses the others by > 1; on each ray the labels are a bijection onto the cluster",
  FreeQ[labs, $Failed] && AllTrue[Range[0, 11], Sort[labs[[# + 1]]] === clusterOf[#] &], ts[Map[vtL[[#]] &, labs, {2}]]];
Print["  max |slope - ball centre| over all rays: ", ScientificForm[Max[Flatten[Table[Abs[lm[[k + 1, "slopes", l]] - V0[[labs[[k + 1, l]], 1]]], {k, 0, 11}, {l, Length[labs[[k + 1]]]}]]], 3],
  ";  smallest certified radius ", ScientificForm[N[Min[V0[[All, 2]]]], 3]];
(* comparison with start-theory's own ball slopes at the reference points (walls theta, a5, a1, a3 at X'_0 and a6, a2, a4 at X'_{-1}) *)
Module[{w0 = {theta, {0, 0, 0, 0, 1, 0}, {1, 0, 0, 0, 0, 0}, {0, 0, 1, 0, 0, 0}}, s0, ok0},
  s0 = localModel[0, w0]["slopes"];
  ok0 = AllTrue[Range[4], Abs[s0[[#]] - th["slopesPlus"][[#, 1]]] <= th["slopesPlus"][[#, 2]] + 10^-100 &];
  chk["L4 my exact slopes of the walls theta, alpha_5, alpha_1, alpha_3 at X'_0 lie in start-theory's certified local-model balls (independent implementations agree)", ok0]];
(* compare with op's table *)
op = Global`pkgGet[SP <> "route2/op/route2-op.m"];
opMap[k_] := Association[Thread[op["rays"][[k + 1, "PhiStarPos"]] -> op["rays"][[k + 1, "labels"]]]];
myMap[k_] := Association[Thread[lm[[k + 1, "phi"]] -> (vtL[[#]] & /@ labs[[k + 1]])]];
chk["L4 my slope labels = op's labels (route2-op.m), all roots of Phi_*(k), k = 0..11", AllTrue[Range[0, 11], KeySort[myMap[#]] === KeySort[opMap[#]] &]];
chk["L4 my m_beta, <beta, v>, omega_+- = op's, k = 0..11", AllTrue[Range[0, 11], Function[k, Module[{r = op["rays"][[k + 1]], mm = Association[Thread[rd[[k + 1, "phi"]] -> rd[[k + 1, "m"]]]], pv = Association[Thread[rd[[k + 1, "phi"]] -> rd[[k + 1, "pairV"]]]]},
     (mm /@ r["PhiStarPos"]) === r["m"] && (pv /@ r["PhiStarPos"]) === r["pairingsV"] && rd[[k + 1, "wp", 1]] === r["omegaPlus"] && rd[[k + 1, "wm", 1]] === r["omegaMinus"]]]]];
(* A values: |<beta, v>|/6 is a property of the label *)
aVals = GroupBy[Flatten[Table[Transpose[{vtL[[#]] & /@ labs[[k + 1]], Abs[rd[[k + 1, "pairV"]]]/6}], {k, 0, 11}], 1], First -> Last, Union];
chk["L4 the tail coefficient |A| = |<beta, v>|/6 depends only on the label (all roots of all 12 rays): 2, 2'', 2' -> 1/3; 1, 1', 1'' -> 1/6; 3 -> 1/2",
  aVals === <|"2" -> {1/3}, "2''" -> {1/3}, "2'" -> {1/3}, "1" -> {1/6}, "1'" -> {1/6}, "1''" -> {1/6}, "3" -> {1/2}|> || KeySort[aVals] === KeySort[<|"2" -> {1/3}, "2''" -> {1/3}, "2'" -> {1/3}, "1" -> {1/6}, "1'" -> {1/6}, "1''" -> {1/6}, "3" -> {1/2}|>], ts[aVals]];
Module[{Vsw = V0}, Vsw[[{5, 6}]] = Vsw[[{6, 5}]];
  ctl["L4-c labels with the certified balls of 1' and 1'' exchanged disagree with op's table", AnyTrue[Range[0, 11], Function[k, Module[{lb = labelOf[k, #, Vsw] & /@ lm[[k + 1, "slopes"]]},
       FreeQ[lb, $Failed] && KeySort[Association[Thread[lm[[k + 1, "phi"]] -> (vtL[[#]] & /@ lb)]]] =!= KeySort[opMap[k]]]]]]];
Print["  (", tm[], ")"];

(* ---------------- L5: R ---------------- *)
tg = Global`pkgGet[SP <> "route2/lr/target/data/e6lr-target.m"];
cols = tg["labels"];                                        (* {1, 1', 1'', 3, 2, 2', 2''} *)
k0of[name_] := If[MemberQ[{"2", "2''", "2'"}, name], 1, 0];
Rof[rdat_, lab_, k0f_] := Table[Sum[If[vtL[[lab[[k + 1, l]]]] === name, rdat[[k + 1, "m", l]] Sign[rdat[[k + 1, "pairV", l]]] q^(k - k0f[name]), 0], {l, Length[lab[[k + 1]]]}], {k, 0, 6}, {name, cols}];
Rmine = Rof[rd, labs, k0of];
Print["  my R (rows rays 0..6, columns ", cols, "): ", ts[Rmine]];
chk["L5 my R = the R of items 1-5 (e6lr-target.m), all 49 entries", Simplify[Rmine - tg["R"]] === ConstantArray[0, {7, 7}]];
chk["L5 det R = 2 Q^18", Factor[Det[Rmine]] === 2 q^18, ts[Factor[Det[Rmine]]]];
(* controls on R *)
rd5 = Table[rayData[k, orbs[[5]]], {k, 0, 11}];
ctl["L5-c sheets from W.omega_5 (the dual 27) instead of W.omega_1: R changes", Simplify[Rof[rd5, labs, k0of] - tg["R"]] =!= ConstantArray[0, {7, 7}],
  "rows changed " <> ts[Select[Range[0, 6], Simplify[(Rof[rd5, labs, k0of] - tg["R"])[[# + 1]]] =!= ConstantArray[0, 7] &]]];
Module[{rdm = rd}, Do[rdm[[k + 1, "m"]] = -rdm[[k + 1, "m"]], {k, 0, 11}];
  ctl["L5-c m_beta = +<omega_-, beta> (wrong orientation of the ray)", Simplify[Rof[rdm, labs, k0of] - tg["R"]] =!= ConstantArray[0, {7, 7}]]];
Module[{rdv = rd}, Do[rdv[[k + 1, "pairV"]] = -rdv[[k + 1, "pairV"]], {k, 0, 11}];
  ctl["L5-c the A-normalisation with the sign of <beta, v> reversed", Simplify[Rof[rdv, labs, k0of] - tg["R"]] =!= ConstantArray[0, {7, 7}]]];
ctl["L5-c the level of 2'' as if its start lift were 0 (kStart = sigma + 2 nStart = -1 instead of 1)", Simplify[Rof[rd, labs, If[# === "2''", -1, k0of[#]] &] - tg["R"]] =!= ConstantArray[0, {7, 7}]];
Module[{lsw = labs /. {5 -> 6, 6 -> 5}}, ctl["L5-c labels 1' and 1'' exchanged", Simplify[Rof[rd, lsw, k0of] - tg["R"]] =!= ConstantArray[0, {7, 7}]]];
Print["  (", tm[], ")"];

(* ---------------- L6: end to end ---------------- *)
gc = Global`pkgGet[SP <> "route2/lr/global/data/global-Cderived.m"];
ap = Global`pkgGet[SP <> "e6i/data/e6lg-apred2.m"]; AinvB = "B" /. ("AinvClosed" /. ap); AinvA = "A" /. ("AinvClosed" /. ap);
gfac = tg["colFactors"];
Mof[C_] := Table[Join[Table[C[[b, p]] gfac[[p]], {p, 5}], {(2 C[[b, 6]] HarmonicNumber[-1 - hh] + Pi C[[b, 7]])/zz, C[[b, 6]]}], {b, 7}];
chk["L6 my reading of the M(C) convention reproduces e6lr-target.m's M from its C_target", Simplify[Mof[tg["Ctarget"]] - tg["M"]] === ConstantArray[0, {7, 7}]];
Mder = Mof[gc["Cderived"]];
chk["L6 EXACT: my R . M(C_derived of item 3, global-Cderived.m) = A^{-1}_pred(B) of Part K (e6lg-apred2.m), all 49 entries", Simplify[Rmine . Mder - AinvB] === ConstantArray[0, {7, 7}]];
ctl["L6-c the same product against labelling A's closed form fails", Simplify[Rmine . Mder - AinvA] =!= ConstantArray[0, {7, 7}]];
ctl["L6-c R from the dual 27 (W.omega_5) times M(C_derived) is not Part K's closed form", Simplify[Rof[rd5, labs, k0of] . Mder - AinvB] =!= ConstantArray[0, {7, 7}]];

Global`pkgPut[<|"labels" -> Table[myMap[k], {k, 0, 11}], "m" -> rd[[All, "m"]], "pairV" -> rd[[All, "pairV"]], "phi" -> rd[[All, "phi"]], "omegaPlus" -> rd[[All, "wp"]], "omegaMinus" -> rd[[All, "wm"]],
   "slopes" -> Map[N[#, 20] &, lm[[All, "slopes"]], {2}], "R" -> Rmine, "aVals" -> aVals|>, OUT <> "data/vf6-lie.m"];
Print[""]; Print["SUMMARY vf6-lie: ", npass, " PASS, ", nfail, " FAIL; controls detected ", nctlDet, " of ", nctl, "  (", tm[], ")"];
