#!/usr/bin/env wolframscript
(* hg-stokes.wls -- the Stokes sector S_+^E = {arg hbar in (0, pi/2), |hbar| large} of the higher-genus argument
   (TypeDCRC def:stokes_typeD transported), its consequences, and the dominance data at the two ends.
     C0(i)   after reflection every Gamma argument has positive real part in S_+ (Z side: j hbar, 1 + hbar, 1 + (j+1) hbar;
             X side: f + hbar/2, 1 - f + hbar/2, 1 + hbar/2), and the direct-form arguments (-hbar/2 + f, -hbar, -(j+1) hbar)
             stay away from the negative real axis, where Stirling's expansion holds.
     C0(ii)  csc(m pi hbar) = -2i e^{i m pi hbar}(1 + O(e^{2 i m pi hbar})): the exact bound |rel. error| <= 2|q|^2m/(1 - |q|^2m)
             on a grid in S_+ (numerical diagnostic of the collapse to a single monomial).
     C0(iii) LR_C: the classical canonical coordinates u_p^cl = nu <lambda_p, <alpha, X>> of the isolated points and of the
             curve are pairwise distinct linear forms in the <alpha_j, X>, j != 3 (the node), for every group.
     C0(iv)  OP: every thimble T_b has a well-defined sheet k_0(b): R_{kb} = (sign) m q^{m_k - k_0(b)} with one k_0(b) per
             column of R(q) (eq:E6IR, eq:E7IR, eq:E8IR), so e^{u_b/z} carries the single monomial q^{k_0(b)}.
   Controls: a Gamma argument from the wrong half-plane; a perturbed weight vector (two points coincide); a column of R
   with two sheets.
   Run:  bash scripts/run-wl-tc.sh 600 work/hg/scripts/hg-stokes.wls > work/hg/logs/hg-stokes.log 2>&1                 *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
Print["hg-stokes.wls   ", DateString[]];
groups = {"e6", "e7", "e8"};
gdata = Association[Table[g -> hgGet["data/" <> g <> "/" <> g <> "-group-data.m"], {g, groups}]];
fixRel = <|"e6" -> "e6-iritani/data/e6i/data/e6lg-fix.m", "e7" -> "e7-iritani/data/eki/data/e7lg-fix.m", "e8" -> "e8-iritani/data/eki/data/e8lg-fix.m"|>;
fix = Association[Table[g -> hgGet[fixRel[g]], {g, groups}]];
Do[Print["  input ", fixRel[g], "  sha256 ", hgSha[fixRel[g]]], {g, groups}];
Rfile = hgDataFile["hg-R.m"]; Rdata = Get[Rfile];
Print["  input ", Rfile, "  (typed from eq:E6IR, eq:E7IR, eq:E8IR)  sha256 ", IntegerString[FileHash[Rfile, "SHA256"], 16, 64]];
allAges = DeleteDuplicates[Join @@ Table["ages" /. gdata[g], {g, groups}]];
fs = DeleteDuplicates[Flatten[allAges]];

(* ============================== C0(i) ============================== *)
section["C0(i)  real parts of the Gamma arguments in S_+"];
grid = Flatten[Table[R Exp[I th], {R, {6, 12, 20}}, {th, {Pi/12, Pi/6, Pi/4, Pi/3, 5 Pi/12}}]];
reflArgs[h_] := Join[Table[j h, {j, 1, 4}], Table[1 + j h, {j, 1, 5}], Table[f + h/2, {f, fs}], Table[1 - f + h/2, {f, fs}], {1 + h/2}];
directArgs[h_] := Join[Table[-h/2 + f, {f, fs}], {-h}, Table[-j h, {j, 2, 5}]];
chk["C0(i) reflected arguments j hbar, 1 + j hbar, f + hbar/2, 1 - f + hbar/2 have Re > 0 at 15 points of S_+ (|hbar| = 6, 12, 20)",
  And @@ Flatten[Table[Re[N[a, 30]] > 0, {h, grid}, {a, reflArgs[h]}]]];
chk["C0(i) direct-form arguments -hbar/2 + f, -hbar, -j hbar lie at angular distance >= arg(hbar) - 0.02 from the negative real axis there (Stirling applies in the direct form too)",
  And @@ Flatten[Table[Pi - Abs[Arg[N[a, 30]]] >= Arg[N[h, 30]] - 1/50, {h, grid}, {a, directArgs[h]}]]];
ctrl["Gamma(-(j+1) hbar) unreflected has Re < 0 in S_+ (it is the argument that the reflection removes)",
  And @@ Table[Re[N[-2 h, 30]] < 0, {h, grid}]];

(* ============================== C0(ii) ============================== *)
section["C0(ii)  collapse of csc(m pi hbar) and sec(pi hbar) to a single exponential (numerical diagnostic)"];
errs = Table[Module[{q2 = Abs[Exp[2 I Pi h]]^m, e1, e2},
    e1 = Abs[Csc[m Pi h]/(-2 I Exp[I m Pi h]) - 1]; {e1, 2 q2/(1 - q2)}] /. h -> N[hh, 40], {hh, grid}, {m, 1, 5}];
chk["C0(ii) |csc(m pi hbar)/(-2i e^{i m pi hbar}) - 1| <= 2|q|^2m/(1 - |q|^2m) at the 15 grid points, m = 1..5",
  And @@ Flatten[Map[#[[1]] <= #[[2]] &, errs, {2}]]];
secErr = Table[Abs[Sec[Pi h]/(2 Exp[I Pi h]) - 1] /. h -> N[hh, 40], {hh, grid}];
chk["C0(ii) |sec(pi hbar)/(2 e^{i pi hbar}) - 1| <= 2|q|^2/(1 - |q|^2) there",
  And @@ Table[secErr[[i]] <= 2 Abs[Exp[2 I Pi grid[[i]]]]/(1 - Abs[Exp[2 I Pi grid[[i]]]]), {i, Length[grid]}]];
Do[Print["   |hbar| = ", Abs[grid[[i]]] // N, ", arg = ", Round[Arg[grid[[i]]]/Degree], " deg:  rel. error of csc(pi hbar) ~ -2i q = ",
    ScientificForm[N[errs[[i, 1, 1]], 3]], ",  of csc(4 pi hbar) = ", ScientificForm[N[errs[[i, 4, 1]], 3]]], {i, {1, 3, 5, 11, 13, 15}}];

(* ============================== C0(iii) ============================== *)
section["C0(iii)  LR_C: the classical canonical coordinates are pairwise distinct for every group"];
Do[Module[{lamP = "lamP" /. fix[g], lamC = "lamC" /. fix[g], pts = "pts" /. fix[g], all, diffs, node = 3},
   all = Append[lamP, lamC];
   diffs = Flatten[Table[all[[i]] - all[[j]], {i, Length[all]}, {j, i + 1, Length[all]}], 1];
   chk[g <> ": the " <> ToString[Length[lamP]] <> " isolated points and the curve have pairwise distinct weight vectors lambda (" <>
       ToString[Length[diffs]] <> " differences, all nonzero)", And @@ (# =!= ConstantArray[0, Length[#]] & /@ diffs)];
   chk[g <> ": every difference has zero component at the node 3 (lambda_3 = " <> ToString[lamC[[node]]] <> " for all): u_p^cl - u_C^cl does not depend on Q_3",
     And @@ (#[[node]] == 0 & /@ diffs)];
   chk[g <> ": lambda_p - lambda_C >= 0 componentwise for every isolated p (in S_+, Re hbar > 0, the points dominate the curve; for Re hbar < 0 the curve dominates)",
     And @@ Flatten[Table[(lamP[[i]] - lamC) // (# >= 0 & /@ # &), {i, Length[lamP]}]]];
   Print["   ", g, ": lambda_p - lambda_C = ", Table[lamP[[i]] - lamC, {i, Length[lamP]}], "  (", pts[[All, 1]], ")"]],
 {g, groups}];
ctrl["a perturbed weight vector (p_1 := p_12 in E6) makes two classical canonical coordinates coincide (detected)",
  Module[{lamP = "lamP" /. fix["e6"]}, lamP[[2]] = lamP[[1]]; Length[DeleteDuplicates[lamP]] < Length[lamP]]];

(* ============================== C0(iv) ============================== *)
section["C0(iv)  OP: the sheet k_0(b) of every thimble from the columns of R(q)"];
Do[Module[{d = g /. Rdata, R, rowExp, cols, sheets, ok, dets},
   R = "R" /. d; rowExp = "rowExp" /. d; cols = "cols" /. d;
   dets = Factor[Det[R]];
   chk[g <> ": det R(q) = " <> ToString[InputForm["det" /. d]] <> " (eq:E" <> StringTake[g, {2}] <> "IR)", Simplify[dets - ("det" /. d)] === 0];
   sheets = Table[Module[{rows = Select[Range[Length[R]], R[[#, b]] =!= 0 &], ex},
       ex = Table[rowExp[[r]] - Exponent[R[[r, b]], q], {r, rows}];
       {cols[[b]], rows, DeleteDuplicates[ex]}], {b, Length[cols]}];
   ok = And @@ (Length[#[[3]]] == 1 & /@ sheets);
   chk[g <> ": every column b of R has one sheet k_0(b): R_{kb} = (sign) m q^{m_k - k_0(b)}", ok];
   Print["   ", g, ": k_0(b) = ", Table[s[[1]] -> First[s[[3]]], {s, sheets}]];
   chk[g <> ": every entry of R is 0 or (integer) q^(integer), and R^-1 has entries in Q[q, q^-1]",
     And @@ Flatten[Map[(# === 0 || laurentQ[#, q]) &, R, {2}]] && And @@ Flatten[Map[laurentQ[#, q] &, Inverse[R], {2}]]]],
 {g, groups}];
ctrl["a column with two sheets is detected (E6 column 1 with its row 6 entry replaced by -q^5)",
  Module[{R = "R" /. ("e6" /. Rdata), rowExp = "rowExp" /. ("e6" /. Rdata), rows, ex},
   R[[7, 1]] = -q^5; rows = Select[Range[7], R[[#, 1]] =!= 0 &]; ex = Table[rowExp[[r]] - Exponent[R[[r, 1]], q], {r, rows}];
   Length[DeleteDuplicates[ex]] > 1]];

finish["hg-stokes"];
