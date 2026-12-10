#!/usr/bin/env wolframscript
(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];
(* ::Package:: *)

(* ==========================================================================
   e6-jets.wls  --  phase E5 of the E6 scale-up: exponential solutions of the full six-variable QDE and the 42 one-jets.

   From the structure constants C_gh^m of [C^2/2T] in tau (jop-e6-NJ<NJ>.m, degree NJ - 2, rational), for each of the
   seven branches v = (w^(alpha)_{-1}, ..., w^(alpha)_[6']) (the central characters on the twisted sectors, in Q(omega)):
     * L_alpha from the eikonal identity  d_gL d_hL = C_gh^0 + sum_k C_gh^k d_kL,  degree by degree (unique?)
     * A_alpha = sum_j z^j A_j from the transport recursion, A_0(0) = 1, A_j(0) = 0 (j >= 1)  (unique?)
     * the 1-jet identity  d_c A_alpha(0; z) = w^(alpha)_c F_c(z)  for all 7 alpha and 6 c, at z-orders 0..NJ-3,
       with F_c from lem:gammadelta (four distinct series: c = [-1], [4], [3]/[3'], [6]/[6']).
   With constants to degree QD = NJ - 2 the eikonal identity determines L to degree QD + 1 only (its degree-n residual
   needs C to degree n).  The degree-n transport residual contains d_g d_h L * A, i.e. L to degree n + 2, so A_0 is
   determined to degree QD, and A_j (whose source is the Hessian of A_{j-1}) to degree QD - j: the 1-jet of A_j exists
   for j <= QD - 1 = NJ - 3.  (An earlier version asked for A_0 to degree QD + 1 and ZK = NJ - 2; the degree-(QD + 1)
   transport system is then inconsistent -- 0 Solve solutions -- and no branch could pass at any NJ.)
   Arithmetic: Q(omega) as polynomials in rh = w^4 = e^{i pi/3} with rh^2 = rh - 1 (omega = rh - 1).  Each degree step is a
   constant 21 x 6 linear system per monomial, solved over Q by writing Q(omega) = Q + rh Q (see the comment above solveL).
   Cross-check: the [-1]- and [4]-jets on the three slice branches against e6-slice-DS18.m (if present).

   Run:  wolframscript -file e6-jets.wls [NJ]            (default 6)  the monolithic run: all seven branches, both controls,
                                                                      the slice cross-check, e6-jets-NJ<NJ>.m
   Staged modes (same results, split for a cluster; NJ is then mandatory):
         wolframscript -file e6-jets.wls NJ branch B    B = 1..7 (irrNames order 1, 1', 1'', 2, 2', 2'', 3): L, A_0..A_ZK and
                                                        the six 1-jets of branch B only  ->  <work>/jets-NJ<NJ>-b<B>.m
         wolframscript -file e6-jets.wls NJ control     the perturbed-C_{[4][4]}^{[4]} control (needs its own solves)
                                                                                         ->  <work>/jets-NJ<NJ>-control.m
         wolframscript -file e6-jets.wls NJ merge       reads the 7 branch files + the control file, recomputes the jet
                                                        identities from the stored jets, runs every remaining check of the
                                                        monolithic run and writes e6-jets-NJ<NJ>.m exactly as it would
   <work> = Environment["E6WORK"] if set, else <this directory>/slurm/work.  Part files are written as <name>.m.part and
   renamed on success; a task whose own checks FAIL writes <name>.m.FAILED instead (so RESUME=1 recomputes it and the
   merge names it).  Every part file records the SHA256 of the input jop-e6-NJ<NJ>.m; the merge refuses a missing,
   unreadable, mismatched or stale (different input hash) part file (FAIL line, exit 1).  If the merge's output
   e6-jets-NJ<NJ>.m already exists (a monolithic/golden file) it is first copied to e6-jets-NJ<NJ>.m.golden.
   Unknown modes or malformed indices exit with code 2 before any computation.
   ========================================================================== *)

$args = Rest[$ScriptCommandLine];
usageExit[msg_] := (Print["ERROR  ", msg]; Print["usage: e6-jets.wls [NJ] [branch B | control | merge]   (B = 1..7; NJ >= 3)"]; Exit[2]);
parseInt[s_String] := If[StringMatchQ[s, DigitCharacter ..], ToExpression[s], $Failed];
NJ = If[Length[$args] >= 1, parseInt[$args[[1]]], 6];
If[! (IntegerQ[NJ] && NJ >= 3), usageExit["NJ must be an integer >= 3 (ZK = NJ - 3 >= 0), got " <> If[Length[$args] >= 1, $args[[1]], "(none)"]]];
MODE = If[Length[$args] >= 2, $args[[2]], "all"];
BR = 0;
Switch[MODE,
  "all", Null,
  "branch", If[Length[$args] != 3, usageExit["mode branch needs exactly one index B = 1..7"]];
            BR = parseInt[$args[[3]]]; If[! (IntegerQ[BR] && 1 <= BR <= 7), usageExit["branch index must be 1..7, got " <> $args[[3]]]],
  "control" | "merge", If[Length[$args] != 2, usageExit["mode " <> MODE <> " takes no further argument"]],
  _, usageExit["unknown mode '" <> MODE <> "'"]];

QD = NJ - 2; ZK = NJ - 3;                                             (* see the header: A_j is determined to degree QD - j *)
$nFail = 0; $nPass = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]}, If[ok, $nPass++, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 70 - StringLength[s]]]]);
istr[e_] := ToString[e, InputForm];
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t0 = AbsoluteTime[], res}, res = expr; Print["  [", label, ": ", ToString[Round[AbsoluteTime[] - t0, 0.1]], " s]"]; res];

redR[e_] := FixedPoint[Expand[# /. rh^n_Integer /; n >= 2 :> rh^(n - 2) (rh - 1)] &, Expand[e]];
toRh[e_] := redR[e /. w^n_Integer :> rh^(n/4)];                      (* only for expressions in w^4 *)

dir = pkgData <> "/e6";   (* inputs are read from the shared data folder of the package *)
(* ---------- part files of the staged modes ---------- *)
workDir = With[{e = Environment["E6WORK"]}, If[StringQ[e] && StringLength[e] > 0, e, pkgOut <> "/e6-jets-work"]];
partPath[name_] := FileNameJoin[{workDir, name}];
abortRun[msg_] := (Print["FAIL  ", msg]; $nFail++; Print[""]; Print["  checks: ", $nPass, " passed, ", $nFail, " failed"]; Print["SOME CHECKS FAILED"]; Exit[1]);
(* a task whose checks failed writes <name>.FAILED (never a valid part file); either way any older copy of the other kind is removed *)
putPart[expr_, name_] := Module[{f = partPath[name], failed = $nFail > 0, fOut, tmp},
  If[! DirectoryQ[workDir], CreateDirectory[workDir, CreateIntermediateDirectories -> True]];
  fOut = If[failed, f <> ".FAILED", f];
  tmp = fOut <> ".part"; Put[expr, tmp];
  If[FileExistsQ[f], DeleteFile[f]]; If[FileExistsQ[f <> ".FAILED"], DeleteFile[f <> ".FAILED"]];
  RenameFile[tmp, fOut];
  Print["  written ", fOut, If[failed, "   (this task FAILED its checks: not a part file; RESUME=1 recomputes it)", ""]]; fOut];
missingNote[name_] := If[FileExistsQ[partPath[name] <> ".FAILED"], name <> " (a " <> name <> ".FAILED exists: that task failed its own checks)", name];
getPart[name_, stage_, index_] := Module[{f = partPath[name], d},
  If[! FileExistsQ[f], abortRun["part file missing: " <> partPath[missingNote[name]]]];
  d = Quiet[Check[Get[f], $Failed]];
  If[! (ListQ[d] && d =!= {} && AllTrue[d, MatchQ[#, _String -> _] &]), abortRun["part file unreadable or not a list of rules: " <> f]];
  If[! (("NJ" /. d) === NJ && ("stage" /. d) === stage && ("index" /. d) === index && ("script" /. d) === "e6-jets.wls"),
   abortRun["part file header mismatch (expected NJ = " <> ToString[NJ] <> ", stage " <> stage <> ", index " <> istr[index] <> "): " <> f]];
  If[("inputHash" /. d) =!= inputHash,
   abortRun["part file computed from a different " <> inputName <> " (SHA256 " <> hashStr["inputHash" /. d] <> " in the file, " <> hashStr[inputHash] <> " now): stale, re-run the task: " <> f]];
  d];
If[MODE =!= "all" && Context[w] =!= "Global`", abortRun["the symbol w is not in Global` (the script was wrapped in a package context; part files would be wrong)"]];
(* the input whose change makes every part file stale: its SHA256 goes into every part header and is compared by getPart *)
inputName = "jop-e6-NJ" <> ToString[NJ] <> ".m"; inputFile = FileNameJoin[{dir, inputName}];
If[! FileExistsQ[inputFile], abortRun["input file missing: " <> inputFile <> " (run jop-e6.wls " <> ToString[NJ] <> " or the E1 chain of slurm/submit-jop.sh first)"]];
inputHash = FileHash[inputFile, "SHA256"];
hashStr[h_] := If[IntegerQ[h], IntegerString[h, 16, 64], "(none)"];
partHeader[stage_, index_] := {"NJ" -> NJ, "stage" -> stage, "index" -> index, "script" -> "e6-jets.wls", "version" -> $Version, "inputFile" -> inputName, "inputHash" -> inputHash};
If[MODE =!= "all", Print["  input ", inputName, " SHA256 ", hashStr[inputHash], "  (recorded in / compared with every part file)"]];
If[MODE === "merge", With[{miss = Select[Append[Table["jets-NJ" <> ToString[NJ] <> "-b" <> ToString[al] <> ".m", {al, 7}], "jets-NJ" <> ToString[NJ] <> "-control.m"], ! FileExistsQ[partPath[#]] &]},
   If[miss =!= {}, abortRun["merge: part files missing in " <> workDir <> ": " <> StringRiffle[missingNote /@ miss, ", "]]]]];

data = Get[FileNameJoin[{dir, "e6-group-data.m"}]];
{classNames, irrNames, clSize, dims, chi, ages, wch, invClass} = {"classNames", "irrNames", "clSize", "dims", "chi", "ages", "wch", "invClass"} /. data;
jdata = Get[inputFile];
Cup = "Cup" /. jdata; J = "J" /. jdata;
r = 7; tv = {t1, t2, t3, t4, t5, t6};
check["structure constants loaded: 7x7x7, w-free (rational), degree <= " <> ToString[QD], Dimensions[Cup] === {7, 7, 7} && FreeQ[Cup, w]];
check["the central characters involve w only through w^4 (they lie in Q(omega))", FreeQ[wch, w^n_ /; ! IntegerQ[n/4]] && FreeQ[wch /. w^n_Integer :> rh^(n/4), w]];
wtw = Table[toRh[wch[[a, 2 ;; 7]]], {a, r}];
Print["E5: exponential solutions of the full QDE of [C^2/2T], constants to degree ", QD, ", 1-jets to z^", ZK, If[MODE === "all", "", "  [mode " <> MODE <> If[MODE === "branch", " " <> ToString[BR], ""] <> "]"]];

homPart[e_, p_] := Coefficient[Expand[e /. Thread[tv -> $tt tv]], $tt, p];
cutDeg[e_, d_] := With[{ex = Expand[e /. Thread[tv -> $tt tv]]}, Sum[Coefficient[ex, $tt, p], {p, 0, d}]];
monos[d_] := (Times @@ (tv^#)) & /@ Select[Tuples[Range[0, d], 6], Total[#] == d &];
coefList[e_, d_] := Module[{ex = Expand[e]}, Table[Module[{c = ex}, Do[c = Coefficient[c, tv[[i]], Exponent[m, tv[[i]]]], {i, 6}]; c], {m, monos[d]}]];

(* F_c from lem:gammadelta, Bernoulli form *)
NZ = ZK + 2;
bSum[i_, k_] := BernoulliB[k + 1, ages[[i, 1]]] + BernoulliB[k + 1, ages[[i, 2]]];
DeltaSer[i_] := Normal[Series[Exp[Sum[bSum[i, k]/(k (k + 1)) z^k, {k, 1, NZ}]], {z, 0, NZ}]];
Fc = Table[Normal[Series[(Normal[Series[DeltaSer[1]/DeltaSer[i], {z, 0, NZ}]] - 1)/z, {z, 0, ZK}]], {i, 2, r}];   (* index c *)
check["F_[3] = F_[3'], F_[6] = F_[6'], four distinct series", Fc[[3]] === Fc[[4]] && Fc[[5]] === Fc[[6]] && Length[DeleteDuplicates[Fc]] == 4];

section["1. The seven branches at the orbifold point"];
C0 = Map[# /. Thread[tv -> 0] &, Cup, {3}];
eik0[vv_] := Flatten@Table[vv[[g - 1]] vv[[h - 1]] - C0[[g, h, 1]] - Sum[C0[[g, h, k]] vv[[k - 1]], {k, 2, 7}], {g, 2, 7}, {h, g, 7}];
vs = Table[v[i], {i, 6}];
nSol = Length[Solve[eik0[vs] == 0, vs]];
check["the degree-0 eikonal system (21 quadratic equations, 6 unknowns) has exactly 7 solutions", nSol == 7];
check["the seven central-character vectors w^(alpha) (in Q(omega)) are solutions, and pairwise distinct",
  And @@ Table[redR /@ eik0[wtw[[a]]] === ConstantArray[0, 21], {a, r}] && Length[DeleteDuplicates[wtw]] == 7];
branches = wtw;
Print["  branches (w_{-1}, w_[4], w_[3], w_[3'], w_[6], w_[6']), rh = e^{i pi/3}:"]; Do[Print["    ", irrNames[[a]], ": ", istr[branches[[a]]]], {a, r}];

section["2. L and A on each branch, and the 1-jet identity"];
(* Degree-by-degree solves (rewritten 2026-09-15).  At step n the unknown is the homogeneous degree-(n+1) part U of L (resp. A_j),
   and U enters the degree-n part of the residual only through  Q . grad U,  where
       (Q xi)_{gh} = v_g xi_h + v_h xi_g - sum_k C_gh^k(0) xi_k        (v = the branch = the degree-0 part of grad L)
   is a CONSTANT 21 x 6 matrix acting monomial by monomial: the quadratic term of the eikonal has degree 2n > n, and in the
   transport d_g d_h L * U has degree > n.  So the degree-n part R of the residual of the known lower-degree polynomial is
   computed with graded (truncated) products, Q xi_m = -R_m is solved for every degree-n monomial m with one left inverse of Q
   (over Q, writing Q(omega) = Q + rh Q), U = (1/(n+1)) sum_i t_i xi_i (Euler), and Q . grad U + R = 0 is VERIFIED exactly: that
   is the consistency of the system, and it certifies that xi is a gradient.  Q has rank 6 (checked on every call), so the
   solution is unique and is the polynomial that the first version obtained with Solve.  That version put 2 x #monomials
   symbolic unknowns into the full polynomial and expanded the residual BEFORE truncating: it had not finished the degree-5
   step at NJ = 6 after 834 s, and at NJ = 8 it was killed by the out-of-memory handler at 48 GB on the cluster. *)
pairs = Flatten[Table[{a, b}, {a, 6}, {b, a, 6}], 1];                 (* twisted index pairs a <= b; the Cup index is a + 1 *)
gradedParts[p_, dmax_] := Module[{cr = CoefficientRules[Expand[p], tv]},
   If[cr === {}, ConstantArray[0, dmax + 1], Table[FromCoefficientRules[Select[cr, Total[First[#]] == d &], tv], {d, 0, dmax}]]];
prodPart[fp_, gp_, n_] := Sum[If[i + 1 <= Length[fp] && n - i + 1 <= Length[gp], fp[[i + 1]] gp[[n - i + 1]], 0], {i, 0, n}];
cupPartsOf[] := Map[gradedParts[#, QD] &, Cup, {3}];                    (* from the CURRENT Cup: the perturbed control changes it *)
qSetup[vb_] := Module[{c0 = Map[# /. Thread[tv -> 0] &, Cup, {3}], qm, m0, m1, ms, ok},
   qm = Table[redR[vb[[pr[[1]]]] KroneckerDelta[pr[[2]], i] + vb[[pr[[2]]]] KroneckerDelta[pr[[1]], i] - c0[[pr[[1]] + 1, pr[[2]] + 1, i + 1]]], {pr, pairs}, {i, 6}];
   m0 = Map[Coefficient[#, rh, 0] &, qm, {2}]; m1 = Map[Coefficient[#, rh, 1] &, qm, {2}];
   ms = ArrayFlatten[{{m0, -m1}, {m1, m0 + m1}}];                    (* (Q0 + rh Q1)(x0 + rh x1) = (Q0 x0 - Q1 x1) + rh (Q1 x0 + (Q0 + Q1) x1) *)
   ok = MatrixRank[ms] == 12;
   <|"qm" -> qm, "rankOK" -> ok, "lInv" -> If[ok, Inverse[Transpose[ms] . ms] . Transpose[ms], None]|>];
degSolve[rpolys_, qs_, n_] := Module[{rules, keys, xi = ConstantArray[0, 6], u, gradU},
   rules = Association /@ (CoefficientRules[#, tv] & /@ rpolys);
   keys = Union[Flatten[Keys /@ rules, 1]];
   Do[Module[{rv = Lookup[#, Key[m], 0] & /@ rules, sol},
      sol = -qs["lInv"] . Join[Coefficient[#, rh, 0] & /@ rv, Coefficient[#, rh, 1] & /@ rv];
      xi += (sol[[1 ;; 6]] + rh sol[[7 ;; 12]]) (Times @@ (tv^m))], {m, keys}];
   u = redR[tv . xi/(n + 1)];
   gradU = D[u, #] & /@ tv;
   If[(redR /@ (qs["qm"] . gradU + rpolys)) === ConstantArray[0, Length[rpolys]], u, $Failed]];
eikKnown[Lf_, cupP_, n_] := Module[{dP = Table[gradedParts[D[Lf, tv[[i]]], n], {i, 6}]},
   Table[With[{a = pr[[1]], b = pr[[2]]},
     redR[prodPart[dP[[a]], dP[[b]], n] - cupP[[a + 1, b + 1, 1]][[n + 1]] - Sum[prodPart[cupP[[a + 1, b + 1, k + 1]], dP[[k]], n], {k, 6}]]], {pr, pairs}]];
transKnown[dLP_, ddLP_, Af_, srcP_, cupP_, n_] := Module[{dAP = Table[gradedParts[D[Af, tv[[i]]], n], {i, 6}], aP = gradedParts[Af, n]},
   Table[With[{a = pr[[1]], b = pr[[2]]},
     redR[prodPart[dLP[[a]], dAP[[b]], n] + prodPart[dLP[[b]], dAP[[a]], n] - Sum[prodPart[cupP[[a + 1, b + 1, k + 1]], dAP[[k]], n], {k, 6}] +
       prodPart[ddLP[[a, b]], aP, n] - srcP[[a, b]][[n + 1]]]], {pr, pairs}]];
solveL[vb_] := Module[{Lf = vb . tv, s, uniq = True, qs = qSetup[vb], cupP = cupPartsOf[]},
  If[! qs["rankOK"], Print["    (Q has rank < 6 on this branch: the solution would not be unique)"]; Return[<|"L" -> Lf, "uniq" -> False|>]];
  Do[s = degSolve[eikKnown[Lf, cupP, n], qs, n];
   If[s === $Failed, uniq = False; Print["    (the eikonal system for the degree-", n + 1, " part of L is inconsistent)"]; Break[], Lf = redR[Lf + s]], {n, 1, QD}];
  <|"L" -> Lf, "uniq" -> uniq|>];
solveA[Lf_, src_, a0_, dmax_] := Module[{Af = a0, s, uniq = True, vb, qs, cupP = cupPartsOf[], dLP, ddLP, srcP},
  vb = Table[Coefficient[Lf, tv[[i]], 1] /. Thread[tv -> 0], {i, 6}]; qs = qSetup[vb];
  If[! qs["rankOK"], Print["    (Q has rank < 6 on this branch: the solution would not be unique)"]; Return[<|"A" -> Af, "uniq" -> False|>]];
  dLP = Table[gradedParts[D[Lf, tv[[i]]], QD], {i, 6}]; ddLP = Table[gradedParts[D[Lf, tv[[i]], tv[[k]]], QD], {i, 6}, {k, 6}];
  srcP = Map[gradedParts[#, QD] &, src, {2}];
  Do[s = degSolve[transKnown[dLP, ddLP, Af, srcP, cupP, n], qs, n];
   If[s === $Failed, uniq = False; Print["    (the transport system for the degree-", n + 1, " part of A is inconsistent)"]; Break[], Af = redR[Af + s]], {n, 0, dmax - 1}];
  <|"A" -> Af, "uniq" -> uniq|>];

(* one branch: L, A_0..A_ZK and the six 1-jets (the loop body of the monolithic run; used unchanged by mode branch) *)
branchData[al_] := Module[{vb = branches[[al]], Ls, Lf, As = {}, Af, src, sa, jets, uniq = True},
  Ls = timed["branch " <> irrNames[[al]] <> ": L to degree " <> ToString[QD + 1], solveL[vb]];
  Lf = Ls["L"]; uniq = uniq && Ls["uniq"];
  src = ConstantArray[0, {6, 6}];
  timed["branch " <> irrNames[[al]] <> ": A_0..A_" <> ToString[ZK],
   Do[sa = solveA[Lf, src, If[j == 0, 1, 0], QD - j]; Af = sa["A"]; uniq = uniq && sa["uniq"]; AppendTo[As, Af];
    src = Table[-D[Af, tv[[g]], tv[[h]]], {g, 6}, {h, 6}], {j, 0, ZK}]];
  jets = Table[Sum[z^j Coefficient[homPart[As[[j + 1]], 1], tv[[c]]], {j, 0, ZK}], {c, 6}];
  <|"v" -> vb, "L" -> Lf, "A" -> As, "jets" -> jets, "uniq" -> uniq|>];
(* the 1-jet identity of one branch, from its jets (recomputed in every mode, including the merge) *)
branchReport[al_, bd_] := Module[{vb = bd["v"], jets = bd["jets"], tgt},
  tgt = Table[Normal[Series[vb[[c]] Fc[[c]], {z, 0, ZK}]], {c, 6}];
  Do[jetTable[[al, c]] = redR[jets[[c]] - tgt[[c]]] === 0, {c, 6}];
  check["branch " <> irrNames[[al]] <> ": d_c A(0;z) = w_c F_c for all six c through z^" <> ToString[ZK], And @@ jetTable[[al]]];
  Print["    jets through z^2: ", istr[Table[Normal[Series[jets[[c]], {z, 0, 2}]], {c, 6}]]];
  results[irrNames[[al]]] = <|"v" -> vb, "L" -> bd["L"], "A" -> bd["A"], "jets" -> jets|>];
(* the perturbed-constant control (its own solves on the trivial branch) *)
perturbedControl[] := Module[{save = Cup, Ls, Lf, As = {}, Af, src, sa, j2, ok, K = Min[ZK, 3]},
  Cup[[3, 3, 3]] = Expand[Cup[[3, 3, 3]] (1 + t2/100)];
  Ls = solveL[branches[[1]]];
  ok = Catch[If[! Ls["uniq"], Throw[True]]; Lf = Ls["L"]; src = ConstantArray[0, {6, 6}];
    Do[sa = solveA[Lf, src, If[j == 0, 1, 0], QD - j]; If[! sa["uniq"], Throw[True]]; Af = sa["A"]; AppendTo[As, Af]; src = Table[-D[Af, tv[[g]], tv[[h]]], {g, 6}, {h, 6}], {j, 0, K}];
    j2 = Sum[z^j Coefficient[homPart[As[[j + 1]], 1], t2], {j, 0, K}];
    redR[j2 - Normal[Series[6 Fc[[2]], {z, 0, K}]]] =!= 0];
  Cup = save; TrueQ[ok]];
ctrlLabel = "control: a perturbed C_{[4][4]}^{[4]} (scaled by 1 + t2/100) breaks the identity on the trivial branch -- detected";
branchFile[al_] := "jets-NJ" <> ToString[NJ] <> "-b" <> ToString[al] <> ".m";
controlFile = "jets-NJ" <> ToString[NJ] <> "-control.m";

jetTable = ConstantArray[False, {7, 6}]; uniqAll = True; results = <||>;

(* ---------- mode branch B: one branch, then its part file ---------- *)
If[MODE === "branch",
  Module[{bd = branchData[BR]},
   branchReport[BR, bd];
   check["branch " <> irrNames[[BR]] <> ": the eikonal identity and every transport step had a unique solution (rank condition)", bd["uniq"]];
   putPart[Join[partHeader["branch", BR], {"ZK" -> ZK, "alpha" -> BR, "irrName" -> irrNames[[BR]], "v" -> bd["v"], "L" -> bd["L"], "A" -> bd["A"],
      "jets" -> bd["jets"], "uniq" -> bd["uniq"], "jetRow" -> jetTable[[BR]]}], branchFile[BR]]];
  section["Summary"];
  Print["  checks: ", $nPass, " passed, ", $nFail, " failed"];
  Print["  MaxMemoryUsed: ", MaxMemoryUsed[], " bytes"];
  If[$nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]];

(* ---------- mode control: the perturbed-constant control only ---------- *)
If[MODE === "control",
  Module[{ok = timed["perturbed-C control (branch 1, A_0..A_" <> ToString[Min[ZK, 3]] <> ")", perturbedControl[]]},
   check[ctrlLabel, ok];
   putPart[Join[partHeader["control", 0], {"ZK" -> ZK, "ctrlPerturbed" -> ok}], controlFile]];
  section["Summary"];
  Print["  checks: ", $nPass, " passed, ", $nFail, " failed"];
  Print["  MaxMemoryUsed: ", MaxMemoryUsed[], " bytes"];
  If[$nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]];

(* ---------- mode all: the seven branches here; mode merge: the seven branches from their part files ---------- *)
If[MODE === "all",
  Do[Module[{bd = branchData[al]}, branchReport[al, bd]; uniqAll = uniqAll && bd["uniq"]], {al, r}],
  Do[Module[{d = getPart[branchFile[al], "branch", al], bd},
     If[("v" /. d) =!= branches[[al]] || ("ZK" /. d) =!= ZK, abortRun["branch file " <> branchFile[al] <> " belongs to a different branch vector or ZK"]];
     If[Complement[Variables[{"L" /. d, "A" /. d, "jets" /. d}], Join[tv, {rh, z}]] =!= {},
      abortRun["branch file " <> branchFile[al] <> " contains symbols other than t1..t6, rh, z (leaked Solve unknowns)"]];
     If[! (ListQ["A" /. d] && Length["A" /. d] == ZK + 1 && Length["jets" /. d] == 6), abortRun["branch file " <> branchFile[al] <> " has the wrong shape for A or jets"]];
     bd = <|"v" -> ("v" /. d), "L" -> ("L" /. d), "A" -> ("A" /. d), "jets" -> ("jets" /. d), "uniq" -> TrueQ["uniq" /. d]|>;
     Print["  branch ", irrNames[[al]], ": loaded ", partPath[branchFile[al]]];
     branchReport[al, bd]; uniqAll = uniqAll && bd["uniq"]], {al, r}]];
check["the eikonal identity and every transport step had a unique solution on all seven branches (rank condition)", uniqAll];
check["THE 42 ONE-JETS: d_c A_alpha(0;z) = w^(alpha)_c F_c(z) for all 7 alpha, 6 c, through z^" <> ToString[ZK] <> " (" <> ToString[Count[Flatten[jetTable], True]] <> "/42)", And @@ Flatten[jetTable]];
sigA = {1, 3, 2, 4, 6, 5, 7}; sigC = {1, 2, 4, 3, 6, 5};
check["outer Z2: the jet table is invariant under alpha -> sigma(alpha), c -> sigma(c)", jetTable === Table[jetTable[[sigA[[a]], sigC[[c]]]], {a, 7}, {c, 6}]];
check["the jets of the 3-dimensional character in the [3],[3'],[6],[6'] directions vanish (w_c = 0 there), and are nonzero in [-1],[4]",
  With[{j3 = results["3"]["jets"]}, And @@ Table[redR[j3[[c]]] === 0, {c, 3, 6}] && redR[j3[[1]]] =!= 0 && redR[j3[[2]]] =!= 0]];
(* complex conjugation rh -> 1 - rh ALONE maps the branch 1' to 1'' (w^(1'')_c = conj w^(1')_c, see the branch list); the outer Z2
   c -> sigma(c) maps 1' to 1'' as well, so conj composed with sigma fixes 1'.  The first version composed the two and so asked the
   1' jets to be real, which is false in the [3],[3'],[6],[6'] directions: it failed in the first complete run (NJ = 4, 2026-09-14).
   Non-vacuity: the 1' jets do involve rh, so the conjugation is not the identity on them. *)
check["Galois: the jets of 1'' are the complex conjugates (rh -> 1 - rh) of the jets of 1' in the same direction c, and the 1' jets are not real",
  And @@ Table[redR[results["1''"]["jets"][[c]] - (results["1'"]["jets"][[c]] /. rh -> 1 - rh)] === 0, {c, 6}] && ! FreeQ[results["1'"]["jets"], rh]];
check["control: F_[3] and F_[6] swapped is detected on the branch 1'", With[{j = results["1'"]["jets"], vb = results["1'"]["v"]}, redR[j[[3]] - Normal[Series[vb[[3]] Fc[[5]], {z, 0, ZK}]]] =!= 0]];
If[MODE === "all",
  check[ctrlLabel, perturbedControl[]],
  Module[{d = getPart[controlFile, "control", 0]},
   If[("ZK" /. d) =!= ZK || ! BooleanQ["ctrlPerturbed" /. d], abortRun["control file " <> controlFile <> " has the wrong ZK or no boolean result"]];
   Print["  control: loaded ", partPath[controlFile]];
   check[ctrlLabel <> " (verdict relayed from the part file)", "ctrlPerturbed" /. d]]];

section["3. Cross-check against the slice computation"];
sfile = FileNameJoin[{dir, "e6-slice-DS10.m"}];   (* the slice output used by the cited merge run, which read it under the name e6-slice-DS18.m *)
If[FileExistsQ[sfile], Module[{sres = "results" /. Get[sfile], ok = True, n = 0},
   Do[Module[{vb = sb[[1]], G4 = sb[[2]]["G4"], Gm1 = sb[[2]]["Gm1"], al},
      al = SelectFirst[Range[7], branches[[#]][[1 ;; 2]] === vb &];
      If[al === Missing["NotFound"], ok = False,
       n++;
       If[redR[Normal[Series[results[irrNames[[al]]]["jets"][[2]] - G4, {z, 0, ZK}]]] =!= 0 || redR[Normal[Series[results[irrNames[[al]]]["jets"][[1]] - Gm1, {z, 0, ZK}]]] =!= 0, ok = False]]], {sb, sres}];
   check["the [-1]- and [4]-jets of the full transport agree with the slice transport on the three slice branches through z^" <> ToString[ZK] <> " (restricted amplitude = slice amplitude; " <> ToString[n] <> " branches matched)", ok && n == 3]],
  Print["  (e6-slice-DS10.m not present; skipped)"]];

section["Summary"];
Print["  checks: ", $nPass, " passed, ", $nFail, " failed"];
If[MODE =!= "all", Print["  MaxMemoryUsed: ", MaxMemoryUsed[], " bytes"]];
outFile = FileNameJoin[{pkgOut, "e6-jets-NJ" <> ToString[NJ] <> ".m"}];   (* written to out/, never over the shipped data *)
(* the merge never destroys a monolithic/golden output silently: the existing file is kept as <name>.golden (an older .golden is not overwritten) *)
If[MODE === "merge" && FileExistsQ[outFile],
  If[FileExistsQ[outFile <> ".golden"],
   Print["  NOTE  ", outFile, " and its .golden copy both exist: the .golden is kept, the .m is overwritten by this merge"],
   CopyFile[outFile, outFile <> ".golden"]; Print["  NOTE  ", outFile, " existed (monolithic/golden): copied to ", outFile <> ".golden", " before this merge overwrites it"]];
  Print["  acceptance: wolframscript -file slurm/compare-m.wls ", outFile, " ", outFile <> ".golden"]];
Put[{"NJ" -> NJ, "ZK" -> ZK, "jetTable" -> jetTable, "results" -> Normal[results], "note" -> "rh = w^4 = e^{i pi/3}, rh^2 = rh - 1"}, outFile];
If[$nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
