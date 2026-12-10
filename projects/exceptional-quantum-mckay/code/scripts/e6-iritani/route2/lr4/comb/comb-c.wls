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
(* comb-c.wls -- agent comb, item 4: the CERTIFICATE.  For a candidate t*, every event condition of comb-a is shown to hold for ALL t >= t*,
   with the position lemma of comb-b (T0 = 8; its bounds hold for all t >= 8):
       arms  |phi_j| <= K1_j delta^o_j,  |phi_j - phi_j^(1)| <= K2_j delta^(o_j + 1);   C  |phi| <= 2 eps/(1 - eps) + EC3 eps^3,  |phi - 2 log(1 -+ r)| <= EC3 eps^3.
   Every margin M(t) gets an explicit lower bound  g(t) = (increasing leading part) - (decreasing error part)  (or g(t)/t, g(t)/t^2,
   g(t)/(t delta^k) increasing), so g > 0 at t* proves M(t) != 0 with the tabulated sign for all t >= t*.  All inequalities are evaluated in
   exact rational interval arithmetic (comb-lib: pi, log 2, log 3, log 5, sin/cos by series with remainders, e^{-t} from above); no floating
   point enters any certified inequality.  The monotonicity of each bound is by construction (stated per class below):
     - error terms e(t) (B1, B2) are decreasing; e(t) t and e(t) t^2 are decreasing for t >= 4 (e ~ delta^o or eps, o >= 1/2);
     - leading parts: a t + b (a >= 0); A t^2 - B t - C (divided by t^2); s0 + (positive powers of delta) for the exponentially small margins.
   Classes: (A) same argument (bounded / exponentially small), (B1) far-behind, far-beyond (foot outside: f < 0 or f > |B - A|^2),
   same-level, regular, 1/t, plateau, all orders (c = Im[(O - A) conj(B - A)] != 0), (B2) turns.
   Also: NUMERICAL SANITY (not a certificate) of every margin on the critical values of comb-b at t = 10, 15, 20 (50 digits): sign equals the
   certified sign, and the value against its leading form.  Controls: a flipped bend side, a lift shifted by one, errors inflated,
   delta0 of the wrong sign.  Writes data/comb-c.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/comb/comb-lib.wl"];
Print["comb-c.wls  ", DateString[], "  ", $Version];
ca = Global`pkgGet[combDir <> "/data/comb-a.m"]; cb = Global`pkgGet[combDir <> "/data/comb-b-T8.m"];
gtab0 = Global`pkgGet[scrDir <> "/route2/lr/target/data/e6lr-geometry-table.m"]["table"];
chk["the position lemma was proved for T0 = 8 (comb-b)", cb["T0"] == 8];
(* the constants rounded UP to 64-bit dyadic rationals (still upper bounds; keeps the exact arithmetic small) *)
upR[x_] := Ceiling[x 2^64]/2^64;
arms = Map[Function[a, Join[a, <|"K1" -> upR[a["K1"]], "K2" -> upR[a["K2"]]|>]], cb["arms"]];
armOfJ = <|1 -> "p6", 2 -> "E1^E2", 3 -> "E4^E5", 5 -> "p5", 6 -> "p1"|>;
EC3 = upR[cb["C"]["EC3"]];
Print["  constants: ", Table[armOfJ[j] -> {"o" -> arms[armOfJ[j]]["order"], "K1" -> N[arms[armOfJ[j]]["K1"], 5], "K2" -> N[arms[armOfJ[j]]["K2"], 5]}, {j, {1, 2, 3, 5, 6}}], ",  EC3 = ", N[EC3, 5]];
(* all constants rational (upper bounds) *)
chk["all position constants are exact rationals", AllTrue[Flatten[{Table[{arms[p]["K1"], arms[p]["K2"]}, {p, Keys[arms]}], EC3}], Element[#, Rationals] &]];

(* ---------------- interval data at t* ---------------- *)
ivS12 := ivS12 = ivSinPiQ[1/12]; ivS8 := ivS8 = ivSinPiQ[1/8]; ivC8 := ivC8 = ivCosPiQ[1/8];
setT[ts_] := Module[{},
   tS = ts; dS = Ceiling[expNegUp[ts] 2^200]/2^200; eS = ivSqrtQ[dS][[2]];            (* upper bounds of delta = e^{-t}, eps = e^{-t/2} at t* *)
   (* B1_j, B2_j at t* (upper bounds; decreasing in t) *)
   B1 = Table[If[MemberQ[{4, 7}, j], 2 eS/(1 - eS) + EC3 eS^3, arms[armOfJ[j]]["K1"] dS^arms[armOfJ[j]]["order"]], {j, 7}];
   B2 = Table[If[MemberQ[{4, 7}, j], EC3 eS^3, arms[armOfJ[j]]["K2"] dS^(arms[armOfJ[j]]["order"] + 1)], {j, 7}]];
errOf[id_] := If[id === "far", B1[[5]], B1[[id[[1]]]]];
leadOfId[id_, k0_] := ptLead[id, k0];
(* upper bound of |P0 - Q0| at t*: |dL| t + |da| + pi |dy| *)
normUp[d_] := ivAdd[ivAdd[iv[Abs[d["dL"]] tS], ivAbsIv[ivLogVec[d["da"]]]], ivScale[ivPiC, Abs[d["dy"]]]][[2]];
ivAbsIv[{a_, b_}] := If[a >= 0, {a, b}, If[b <= 0, {-b, -a}, {0, Max[-a, b]}]];
(* the value pi (C1 t + C0vec . logs) at t* as an interval *)
piLin[C1_, C0vec_] := ivMul[ivPiC, ivAdd[iv[C1 tS], ivLogVec[C0vec]]];

(* ================= per-class lower bounds ================= *)
(* returns <|lb -> exact rational lower bound of sgn*M at t* (must be > 0), sgn -> certified sign, how -> text|> *)
certB1[r_, s_] := Module[{k0 = s["k0"], A, B, O, dBA, dOA, dOB, eA, eB, eO, nBA, nOA, nOB, errC, cls = r["class"], lb, sgn, how},
   A = leadOfId[r["A"], k0]; B = leadOfId[r["B"], k0]; O = leadOfId[r["O"], k0];
   dBA = diffLead[B, A]; dOA = diffLead[O, A]; dOB = diffLead[O, B];
   eA = errOf[r["A"]]; eB = errOf[r["B"]]; eO = errOf[r["O"]];
   nBA = normUp[dBA]; nOA = normUp[dOA]; nOB = normUp[dOB];
   errC = (eO + eA) nBA + nOA (eB + eA) + (eO + eA) (eB + eA);          (* |c - c0| (and |f - f0|) at t*; decreasing in t for t >= 4 *)
   Switch[cls,
    "regular" | "1/t",
    (* c0 = pi (C1 t + C0): C1 != 0 (regular) with sign(C1) (C1 t* + C0) > 0, or C1 = 0 (1/t) *)
    Module[{cf = cForm[A, B, O], v}, v = piLin[cf["C1"], cf["C0vec"]]; sgn = ivSignOf[v]; lb = If[sgn == 0, -1, sgn v][[1]] - errC;
     If[cf["C1"] != 0 && Sign[cf["C1"]] != sgn, lb = -1];                  (* the leading part must increase in |.| *)
     how = cls <> ": |pi (C1 t + C0)| - err"],
    "same-level",
    (* O - A (or O - B) = pi i dy + D, D = 0 (same label) or the C counterpart offset (|D| <= B1_4 + B1_7); c = pi dy (X_B - X_A) + Im[D conj(B - A)] *)
    Module[{atA = (r["at"] === "A"), dy, sameLab, Dup, xBA, xlo},
     dy = If[atA, dOA["dy"], dOB["dy"]]; sameLab = (If[atA, r["A"], r["B"]][[1]] == r["O"][[1]]);
     Dup = If[sameLab, 0, B1[[4]] + B1[[7]]];
     If[dBA["dL"] == 0,
      (* the edge 5:-1 -> far: X_B - X_A = log 50 exactly *)
      xlo = ivLogVec[log50vec][[1]],
      xlo = Abs[dBA["dL"]] tS - ivAbsIv[ivLogVec[dBA["da"]]][[2]] - eA - eB];
     sgn = Sign[dy] If[dBA["dL"] == 0, 1, Sign[dBA["dL"]]];
     lb = ivMul[ivPiC, iv[Abs[dy]]][[1]] xlo - Dup (nBA + eA + eB);
     how = "same-level: pi |dy| |X_B - X_A| - |D| |B - A|"],
    "far-behind" | "far-beyond",
    (* f = Re[(P - Q) conj(B - A)] with (P, Q) = (O, A) (behind: f < 0) or (O, B) (beyond: f > 0);
       f0 = (dL t + da)(DL t + Da) + pi^2 dy Dy; sgn f0 = sign(dL DL) for large t; lower bound of sgn*f0: A2 t^2 - A1 t - A0 *)
    Module[{d = If[cls === "far-behind", dOA, dOB], s0, A2c, A1c, A0c, lg, pi2},
     s0 = If[dBA["dL"] == 0, Sign[d["dL"]] 1, Sign[d["dL"] dBA["dL"]]];
     sgn = s0;
     pi2 = ivMul[ivPiC, ivPiC][[2]];
     If[dBA["dL"] == 0,
      (* f = (dL t + da) log 50 + pi^2 dy Dy + err;  sgn f >= |dL| log50 t - |da| log50 - pi^2 |dy Dy| - err *)
      lg = ivLogVec[log50vec];
      lb = Abs[d["dL"]] tS lg[[1]] - ivAbsIv[ivLogVec[d["da"]]][[2]] lg[[2]] - pi2 Abs[d["dy"] dBA["dy"]] - errC,
      A2c = Abs[d["dL"] dBA["dL"]];
      A1c = ivAbsIv[ivAdd[ivScale[ivLogVec[dBA["da"]], d["dL"]], ivScale[ivLogVec[d["da"]], dBA["dL"]]]][[2]];
      A0c = ivAbsIv[ivMul[ivLogVec[d["da"]], ivLogVec[dBA["da"]]]][[2]] + pi2 Abs[d["dy"] dBA["dy"]];
      lb = A2c tS^2 - A1c tS - A0c - If[cls === "far-behind", errC, (eO + eB) nBA + nOB (eB + eA) + (eO + eB) (eB + eA)]];
     how = cls <> ": foot outside the segment"],
    "plateau",
    (* c = Im[D conj(B - A)], D = partner offset = -+4 atanh(r) + O(EC3 eps^3); leading -+4 eps (s8 X - c8 pi Y), u = B0 - A0 = X + i pi Y *)
    Module[{V = If[r["at"] === "A", r["A"], r["B"]], sD, rho, uUp, lead},
     sD = If[V[[1]] == 4, -1, 1];                               (* D ~ -4r when the C vertex is 4 (partner 7), +4r when it is 7 (partner 4) *)
     sgn = sD Sign[dBA["dL"]];
     rho = eS^2/(3 (1 - eS^2)) + EC3 eS^2/2;
     uUp = nBA;
     lead = ivSub[ivMul[ivS8, iv[Abs[dBA["dL"]] tS]], ivAdd[ivMul[ivS8, ivAbsIv[ivLogVec[dBA["da"]]]], ivMul[ivC8, ivScale[ivPiC, Abs[dBA["dy"]]]]]][[1]];
     lb = 4 eS (lead - rho uUp - (1 + rho) (eA + eB));
     (* 4 eps is an UPPER bound of 4 e^{-t/2}: the bracket must be positive; the prefactor only scales *)
     how = "plateau: 4 eps [s8 |dL| t - s8 |da| - c8 pi |dy| - rho |u| - (1 + rho)(e_A + e_B)]"],
    "all orders",
    (* T[2''] edge 1: A = 2:1 (E1^E2), B = 1:0 (p6), O = 3:1 (E4^E5); c = t (3 Im phi_O - 2 Im phi_A - Im phi_B) + Im(x conj y) *)
    Module[{KA = arms["E1^E2"]["K2"], KO = arms["E4^E5"]["K2"], KB = arms["p6"]["K2"], lead, xy, e2A, e2O, e2B, nB1A1, nO1A1, s12 = ivS12},
     (* 3 Im phi_O - 2 Im phi_A - Im phi_B >= delta (2 + s12 - 3 delta) at first order (Im phi_O = -delta^2, Im phi_A = -delta (1 + s12/2), Im phi_B = -delta^4) *)
     lead = (2 + s12[[1]] - 3 dS);                              (* times t delta *)
     xy = (2 dS^2 + 5/2 dS) (2 dS^4 + 5/2 dS);                   (* |x| |y| <= (|phi_O| + |phi_A|)(|phi_B| + |phi_A|) *)
     e2A = KA dS^2; e2O = KO dS^3; e2B = KB dS^5;
     nB1A1 = 3 tS + 2 dS^4 + 5/2 dS; nO1A1 = tS + 2 dS^2 + 5/2 dS;
     (* g/(t delta) = lead - xy/(t delta) - [(e2O + e2A) nB1A1 + nO1A1 (e2B + e2A) + (e2O + e2A)(e2B + e2A)]/(t delta): increasing in t *)
     lb = lead - xy/(tS dS) - ((e2O + e2A) nB1A1 + nO1A1 (e2B + e2A) + (e2O + e2A) (e2B + e2A))/(tS dS);
     sgn = 1;
     how = "all orders: t delta [2 + sin(pi/12) - 3 delta] - |x||y| - second-order errors, divided by t delta"]];
   <|"lb" -> lb, "sgn" -> sgn, "how" -> how|>];

(* (B2) turns *)
certTurn[r_, s_] := Module[{k0 = s["k0"], ids = vertIds[s], k = r["bend"], P, V, Nx, e1, e2, eP, eV, eN, err, v, lb, sgn},
   P = leadOfId[ids[[k]], k0]; V = leadOfId[ids[[k + 1]], k0]; Nx = leadOfId[ids[[k + 2]], k0];
   e1 = diffLead[V, P]; e2 = diffLead[Nx, V];
   eP = errOf[ids[[k]]]; eV = errOf[ids[[k + 1]]]; eN = errOf[ids[[k + 2]]];
   err = (eN + eV) normUp[e1] + normUp[e2] (eV + eP) + (eN + eV) (eV + eP);
   Module[{tf = tForm[P, V, Nx]}, v = piLin[tf["T1"], tf["T0vec"]]; sgn = ivSignOf[v];
    lb = If[sgn == 0, -1, (sgn v)[[1]]] - err;
    If[tf["T1"] != 0 && Sign[tf["T1"]] != sgn, lb = -1]];
   If[sgn != r["side"], lb = -1];
   <|"lb" -> lb, "sgn" -> sgn, "how" -> If[r["T1"] != 0, "turn ~t", "turn bounded (far-end alignment)"]|>];

(* (A) same argument *)
certSA[r_] := Module[{a = r["pair"][[1]], b = r["pair"][[2]], lb, sgn, how},
   If[r["class"] === "bounded",
    lb = ivScale[ivPiC, r["dist"]][[1]] - B1[[a]] - B1[[b]]; sgn = Sign[r["mq"]]; how = "bounded: pi dist - B1_a - B1_b",
    Module[{s12 = ivS12[[1]], s8 = ivS8[[1]], K = arms},
     Switch[{a, b},
      {1, 2}, lb = (1 + s12/2) - dS^3 - K["p6"]["K2"] dS^4 - K["E1^E2"]["K2"] dS; sgn = 1; how = "delta [1 + s12/2 - delta^3 - K2 terms]",
      {1, 3}, lb = 1 - dS^2 - K["p6"]["K2"] dS^3 - K["E4^E5"]["K2"] dS; sgn = 1; how = "delta^2 [1 - delta^2 - K2 terms]",
      {2, 3}, lb = (1 + s12/2) - dS - K["E1^E2"]["K2"] dS - K["E4^E5"]["K2"] dS^2; sgn = -1; how = "-delta [1 + s12/2 - delta - K2 terms]",
      {4, 7}, lb = s8 - eS^2/(3 (1 - eS^2)) - EC3 eS^2/2; sgn = 1; how = "4 eps [sin(pi/8) - eps^2/(3(1 - eps^2)) - EC3 eps^2/2]",
      {5, 6}, lb = (3/2) s12 (1 - dS^2) - K["p5"]["K2"] dS^3 - K["p1"]["K2"] dS; sgn = 1; how = "delta [(3/2) sin(pi/12)(1 - delta^2) - K2 terms]"]]];
   <|"lb" -> lb, "sgn" -> sgn, "how" -> how|>];

certifyAll[ts_] := Module[{rows = {}},
   setT[ts];
   Do[Module[{s = SelectFirst[strings, #["label"] === r["string"] &], c = certB1[r, SelectFirst[strings, #["label"] === r["string"] &]]},
      AppendTo[rows, Join[<|"kind" -> "B1", "string" -> r["string"], "edge" -> r["edge"], "A" -> r["A"], "B" -> r["B"], "O" -> r["O"], "class" -> r["class"], "at" -> Lookup[r, "at", None]|>, c]]], {r, ca["b1"]}];
   Do[If[KeyExistsQ[r, "T1"], Module[{s = SelectFirst[strings, #["label"] === r["string"] &]},
       AppendTo[rows, Join[<|"kind" -> "B2", "string" -> r["string"], "bend" -> r["bend"], "at" -> r["at"], "class" -> r["class"]|>, certTurn[r, s]]]]], {r, ca["turns"]}];
   Do[AppendTo[rows, Join[<|"kind" -> "A", "pair" -> r["pair"], "class" -> r["class"]|>, certSA[r]]], {r, ca["sameArg"]}];
   rows];

section["the certificate at candidate t*"];
(* obstacles outside the Im window of an edge: vertical distance > 2 pi - (e_O + max e_vertex) *)
tCands = {8, 9, 10, 11, 12, 13, 14, 16, 18, 20};
res = Association[Table[ts -> certifyAll[ts], {ts, tCands}]];
Do[Module[{rs = res[ts], bad},
   bad = Select[rs, ! (#["lb"] > 0) &];
   Print["  t* = ", ts, ":  ", Length[rs], " conditions, ", Length[rs] - Length[bad], " certified, ", Length[bad], " not certified",
    If[bad === {}, "", "  e.g. " <> ToString[Take[{#["kind"], #["class"], Lookup[#, "string", #["pair"]], Lookup[#, "edge", Lookup[#, "bend", ""]], If[KeyExistsQ[#, "O"], idS[#["O"]], ""], N[#["lb"], 3]} & /@ bad, UpTo[6]]]]]], {ts, tCands}];
tStar = SelectFirst[tCands, AllTrue[res[#], Function[x, x["lb"] > 0]] && AllTrue[Select[tCands, Function[u, u >= #]], Function[u, AllTrue[res[u], Function[x, x["lb"] > 0]]]] &, None];
Print["  smallest candidate t* with every condition certified: ", tStar];
chk["a t* <= 20 exists at which every condition is certified (hence for all t >= t*)", tStar =!= None && tStar <= 20];
If[tStar =!= None,
  setT[tStar];
  chk["all Im-window exclusions: every obstacle outside the Im window of an edge is at vertical distance >= 2 pi - 2 max B1 > 0 from it", 2 ivPiC[[1]] - 2 Max[B1] > 0];
  chk["the far end is beyond every obstacle: Re ell_1' - Re ell_j >= 4 t* - |log(4/27) - log(1/4)| - 2 max B1 > 0 (unique maximal label)", 4 tStar - 1 - 2 Max[B1] > 0];
  chk["distinct critical values: the seven discs are disjoint (different levels, or the C pair: |Re(ell_1 - ell_3)| >= 4 eps cos(pi/8) - ... > 0)",
   ivC8[[1]] - eS^2/(3 (1 - eS^2)) - EC3 eS^2/2 > 0]];
(* the certified signs must agree with the tabulated data: turns with the side, crossings with target's intervals (comb-a signs), plateau with target's sides *)
If[tStar =!= None, Module[{rs = res[tStar], okCross, okPlat},
   okCross = AllTrue[Select[rs, #["kind"] === "B1" && MemberQ[{"regular", "1/t"}, #["class"]] &],
     Function[x, Module[{r = SelectFirst[ca["b1"], #["string"] === x["string"] && #["edge"] == x["edge"] && #["O"] === x["O"] &],
        s = SelectFirst[strings, #["label"] === x["string"] &], dL},
       dL = ptLead[x["B"], s["k0"]]["L"] - ptLead[x["A"], s["k0"]]["L"] + If[x["B"] === "far", 1/2, 0];
       x["sgn"] == r["sign"] Sign[dL]]]];     (* c = (X_B - X_A) v *)
   chk["the certified sign of c on every regular and 1/t crossing is that of comb-a's v times the edge direction (the tabulated lift intervals)", okCross];
   okPlat = AllTrue[Select[rs, #["kind"] === "B1" && #["class"] === "plateau" &],
     Function[x, Module[{tb = gtab0[x["string"]]["plateau"], V = If[x["at"] === "A", x["A"], x["B"]], rowT},
       rowT = SelectFirst[tb, #[[1]] === idS[V] &, None];
       (* target: {vertex, partner, side w.r.t. incoming edge, side w.r.t. outgoing edge}; the edge starts at V (at A) = outgoing *)
       rowT =!= None && rowT[[2]] === idS[x["O"]] && If[x["at"] === "A", rowT[[4]] == x["sgn"], rowT[[3]] == x["sgn"]]]]];
   chk["the certified plateau sides equal target's table (partner side w.r.t. the incoming and outgoing edges of every C vertex)", okPlat]]];

(* ================= the margin table ================= *)
section["the margin table at t* (class, count, smallest certified bracket)"];
If[tStar =!= None, Module[{rs = res[tStar]},
   Do[Module[{sel = Select[rs, #["kind"] === kc[[1]] && #["class"] === kc[[2]] &]},
      If[sel =!= {}, Print["  ", StringPadRight[kc[[1]] <> " " <> kc[[2]], 26], " ", StringPadLeft[ToString[Length[sel]], 4], " conditions;  min lower bound ", e3[Min[sel[[All, "lb"]]]],
        ";  ", sel[[1, "how"]]]]], {kc, Union[{#["kind"], #["class"]} & /@ rs]}]]];

(* ================= controls ================= *)
section["controls"];
If[tStar =!= None, Module[{save},
   setT[tStar];
   (* 1: a flipped bend side: the turn certificate fails *)
   ctrl["the first bend of T[2] with its side flipped is NOT certified (turn sign)",
    ! (certTurn[ReplacePart[SelectFirst[ca["turns"], #["string"] === "2" && #["bend"] == 1 &], "side" -> -1], strings[[1]]]["lb"] > 0)];
   (* 2: RUN 1 (logs/comb-c2-run1-control.log) pre-registered "K2(E1^E2) x 1000 makes (2,2''), (2'',2') and the all-orders crossing fail":
      NOT detected (0 failed) -- ill-posed: at t* = 10, 1000 K2 delta = 0.16 < 1 + sin(pi/12)/2 = 1.13.  Replaced by the control that the
      exponentially small margins cannot be certified from FIRST-order-size bounds of the positions (|phi_2''| <= K1 delta, K1 = 2.50 > 1.13): *)
   Module[{s12 = ivS12[[1]], K1A = arms["E1^E2"]["K1"], K1O = arms["E4^E5"]["K1"], K1B = arms["p6"]["K1"], K1p1 = arms["p1"]["K1"], K1p5 = arms["p5"]["K1"], b12, b23, b56},
    b12 = (1 + s12/2) - dS^3 - K1B dS^3 - K1A;           (* (2, 2''): |m - m1| <= |phi_2| + |phi_2''| + |phi^(1)| terms: bracket with K1 in place of K2 delta *)
    b23 = (1 + s12/2) - dS - K1A - K1O dS;
    b56 = (3/2) s12 (1 - dS^2) - K1p5 dS^2 - K1p1;
    ctrl["from first-order-size position bounds alone the margins (2, 2''), (2'', 2'), (1', 1'') are NOT certified (brackets " <> e3[b12] <> ", " <> e3[b23] <> ", " <> e3[b56] <> ")",
     ! (b12 > 0) && ! (b23 > 0) && ! (b56 > 0)]];
   (* 2b: the plateau partner direction reversed (D ~ +4r at a 4-vertex): the certified sides no longer match target's table *)
   Module[{rowsP = Select[res[tStar], #["kind"] === "B1" && #["class"] === "plateau" &], agreeRev, nAgree},
    agreeRev[x_] := Module[{tb = gtab0[x["string"]]["plateau"], V = If[x["at"] === "A", x["A"], x["B"]], rowT},
      rowT = SelectFirst[tb, #[[1]] === idS[V] &, None]; TrueQ[If[x["at"] === "A", rowT[[4]] == -x["sgn"], rowT[[3]] == -x["sgn"]]]];
    nAgree = Count[rowsP, _?agreeRev];
    ctrl["with the C-pair direction reversed every one of the " <> ToString[Length[rowsP]] <> " plateau sides disagrees with target's table (" <> ToString[Length[rowsP] - nAgree] <> " disagree)",
     Length[rowsP] > 0 && nAgree == 0]];
   (* 3: delta0 of the wrong sign (|c_p6| = 1/2): the tabulated sides of the 14 level-42 crossings on C -> p5 edges are no longer certified *)
   Module[{sv = avecOf, fl},
    avecOf = ReplacePart[avecOf, 1 -> {-1, 0, 0}];
    fl = Count[Select[ca["b1"], #["class"] === "1/t" && #["O"][[1]] == 1 &], _?(Function[r, Module[{s = SelectFirst[strings, #["label"] === r["string"] &], c, dL},
         c = certB1[r, s]; dL = ptLead[r["B"], s["k0"]]["L"] - ptLead[r["A"], s["k0"]]["L"] + If[r["B"] === "far", 1/2, 0];
         c["sgn"] != r["sign"] Sign[dL]]])];
    avecOf = sv;
    ctrl["with |c_p6| = 1/2 (delta0 > 0) exactly the 14 level-42 sides on C -> p5 edges change (" <> ToString[fl] <> ")", fl == 14]];
   (* 4: the all-orders crossing with first-order-size errors only (no second-order position lemma) is NOT certified *)
   Module[{KA = arms["E1^E2"]["K1"], lead, lbad},
    lead = 2 + ivS12[[1]] - 3 dS;
    lbad = lead - (KA dS + arms["E4^E5"]["K1"] dS^2) (4 tS + 5)/(tS dS);
    ctrl["the all-orders crossing with the FIRST-order bounds only (|phi_A| <= K1 delta) cannot be certified (bracket " <> e3[lbad] <> ")", ! (lbad > 0)]]]];

(* ================= numerical sanity: the margins at t = 10, 15, 20 ================= *)
section["numerical sanity (NOT a certificate): every margin on the numerical critical values at t = 10, 15, 20 (50 digits)"];
numOK = True; numStats = <||>;
Do[Module[{ells = cb["numerics"][{t, "ells"}], pos, rs = res[tStar /. None -> 20], signsOK = True, ratios = <||>},
   pos[{j_Integer, n_Integer}, k0_] := ells[[j]] + 2 Pi I n;
   pos["far", k0_] := Log[50] + Re[ells[[5]]] + I Pi k0;
   Do[Module[{val, lead, s},
      Switch[x["kind"],
       "B1", Module[{sp = SelectFirst[strings, #["label"] === x["string"] &], A, B, O, dA},
         A = pos[x["A"], sp["k0"]]; B = pos[x["B"], sp["k0"]]; O = pos[x["O"], sp["k0"]];
         val = Switch[x["class"], "far-behind", Re[(O - A) Conjugate[B - A]], "far-beyond", Re[(O - B) Conjugate[B - A]], _, Im[(O - A) Conjugate[B - A]]];
         lead = Module[{r = SelectFirst[ca["b1"], #["string"] === x["string"] && #["edge"] == x["edge"] && #["O"] === x["O"] &]},
           Switch[x["class"], "regular" | "1/t" | "same-level", N[Pi (r["C1"] t + logVal[r["C0vec"]]), 30], _, None]]],
       "B2", Module[{sp = SelectFirst[strings, #["label"] === x["string"] &], ids, P, V, Nx, r},
         ids = vertIds[sp]; P = pos[ids[[x["bend"]]], sp["k0"]]; V = pos[ids[[x["bend"] + 1]], sp["k0"]]; Nx = pos[ids[[x["bend"] + 2]], sp["k0"]];
         val = Im[(Nx - V) Conjugate[V - P]];
         r = SelectFirst[ca["turns"], #["string"] === x["string"] && #["bend"] == x["bend"] &];
         lead = N[Pi (r["T1"] t + logVal[r["T0vec"]]), 30]],
       "A", Module[{a = x["pair"][[1]], b = x["pair"][[2]], r},
         r = SelectFirst[ca["sameArg"], #["pair"] === x["pair"] &];
         val = Im[ells[[a]] - ells[[b]]] - 2 Pi r["n"];
         lead = If[r["class"] === "bounded", N[Pi r["mq"], 30], None]]];
      If[Sign[val] != x["sgn"], signsOK = False; Print["  SIGN MISMATCH t = ", t, ": ", KeyDrop[x, {"how"}], "  value ", N[val, 6]]];
      If[lead =!= None && lead != 0, AppendTo[ratios, x -> N[val/lead, 8]]];
      If[x["class"] === "all orders", Print["  t = ", t, "  all-orders crossing T[2''] e1 / 3:1: c = ", e3[val], ",  c/(t delta) = ", N[val/(t Exp[-t]), 6],
        " (leading 2 + sin(pi/12) = ", N[2 + Sin[Pi/12], 6], "),  distance to the line = c/|B - A| = ", e3[val/(3 t)], " = ", N[val/(3 t Exp[-t]), 5], " e^{-t}"]];
      If[x["kind"] === "A" && x["class"] === "exp-small", Print["  t = ", t, "  same argument ", labs[[x["pair"]]], ": m = ", e3[val]]]], {x, rs}];
   chk["t = " <> ToString[t] <> ": every one of the " <> ToString[Length[rs]] <> " margins has the certified sign on the numerical critical values", signsOK];
   numOK = numOK && signsOK;
   numStats[t] = <|"minRatio" -> Min[Values[ratios]], "maxRatio" -> Max[Values[ratios]]|>;
   Print["  t = ", t, ": margin / leading form, over the ", Length[ratios], " margins with a nonzero affine leading form: min ", N[Min[Values[ratios]], 6], ", max ", N[Max[Values[ratios]], 6]]],
  {t, {10, 15, 20}}];

(* the leading form of every margin, as text (dl = e^{-t}, ep = e^{-t/2}) *)
leadStr[x_] := Module[{sp, A, B, O},
   Switch[x["kind"],
    "B1", sp = SelectFirst[strings, #["label"] === x["string"] &]; A = ptLead[x["A"], sp["k0"]]; B = ptLead[x["B"], sp["k0"]]; O = ptLead[x["O"], sp["k0"]];
    Switch[x["class"],
     "regular" | "1/t" | "same-level", Module[{cf = cForm[A, B, O]}, "c = pi (" <> ToString[cf["C1"], InputForm] <> " t + " <> ToString[logVal[cf["C0vec"]], InputForm] <> ")"],
     "far-behind" | "far-beyond", Module[{d = If[x["class"] === "far-behind", diffLead[O, A], diffLead[O, B]], ba = diffLead[B, A]},
       If[x["class"] === "far-behind", "f", "f - |B-A|^2"] <> " = (" <> ToString[d["dL"]] <> " t + " <> ToString[logVal[d["da"]], InputForm] <> ")(" <> ToString[ba["dL"]] <> " t + " <>
        ToString[logVal[ba["da"]], InputForm] <> ") + pi^2 (" <> ToString[d["dy"] ba["dy"], InputForm] <> ")"],
     "plateau", Module[{ba = diffLead[B, A], V = If[x["at"] === "A", x["A"], x["B"]]},
       "c = " <> If[V[[1]] == 4, "-", "+"] <> "4 ep (sin(pi/8) (" <> ToString[ba["dL"]] <> " t + " <> ToString[logVal[ba["da"]], InputForm] <> ") - cos(pi/8) pi (" <> ToString[ba["dy"], InputForm] <> "))"],
     "all orders", "c = t dl (2 + sin(pi/12)) + O(t dl^2)  [distance to the line (2/3 + sin(pi/12)/3) dl = 0.7529 e^{-t}]"],
    "B2", Module[{r = SelectFirst[ca["turns"], #["string"] === x["string"] && #["bend"] == x["bend"] &]}, "T = pi (" <> ToString[r["T1"]] <> " t + " <> ToString[logVal[r["T0vec"]], InputForm] <> ")"],
    "A", Module[{r = SelectFirst[ca["sameArg"], #["pair"] === x["pair"] &]},
     If[r["class"] === "bounded", "m = " <> ToString[r["mq"], InputForm] <> " pi",
      Switch[x["pair"], {1, 2}, "m = (1 + sin(pi/12)/2) dl - dl^4 + O(dl^2)", {1, 3}, "m = dl^2 - dl^4 + O(dl^3)", {2, 3}, "m = -(1 + sin(pi/12)/2) dl + dl^2 + O(dl^2)",
       {4, 7}, "m = 4 Im atanh(r) + O(ep^3) = 4 sin(pi/8) ep + O(ep^3)", {5, 6}, "m = (3/2) sin(pi/12) (dl - dl^3) + O(dl^2)"]]]]];
Global`pkgPut[<|"note" -> "agent comb, comb-c: certificate of every event condition for all t >= tStar (rows at tStar: kind A/B1/B2, class, ids, lb = certified lower bound (> 0) of the bracket, sgn = certified sign, how = the form of the bound, lead = the leading form); numStats = margin/leading at t = 10, 15, 20.",
   "tStar" -> tStar, "rows" -> If[tStar === None, None, Map[Append[#, "lead" -> leadStr[#]] &, res[tStar]]], "allCandidates" -> Association[Table[ts -> Count[res[ts], _?(! (#["lb"] > 0) &)], {ts, tCands}]], "numStats" -> numStats|>,
  combDir <> "/data/comb-c.m"];
Print["  wrote data/comb-c.m"];
summaryExit[];
