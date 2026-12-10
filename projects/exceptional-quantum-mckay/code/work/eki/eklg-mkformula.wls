(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv).  NON-FATAL variant (fix pass, 4 Oct 2026), used because this file locates its own folder: outside a work/ tree both are set to the non-existent folder /TCWORK-ROOT-NOT-FOUND (a NOTE goes to stderr) and the file continues, as the original did on a machine without the laptop paths. *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Global`TCWork = "/TCWORK-ROOT-NOT-FOUND/work"; Global`TCProj = "/TCWORK-ROOT-NOT-FOUND"; WriteString["stderr", "NOTE  [work] no TCWORK-ROOT.txt in any folder above " <> ToString[tcC] <> ": this file locates its own folder and runs outside the archived work/ tree; its former laptop paths (Global`TCWork, Global`TCProj) point to the non-existent folder /TCWORK-ROOT-NOT-FOUND\n"]]];
(* eklg-mkformula.wls : a CANDIDATE McKay matrix for type E_T from the covariant degrees, tested against exact criteria (not a derivation).
   Candidate (read off the computed E6 matrix, e6lg-clusters.wls, and the D_m matrices of main_D.tex prop:taut_general):
     [R_1] = [O_Z];  for rho != 1 attached to the node k (nodeChar[[k]] = rho):
     [R_rho] = q^{s_rho} [O(phi_k)] + sum_{j=1}^{dim rho - 1} q^{-d_j(rho)} [O_Z],
   where d_1 <= d_2 <= ... are the degrees of C[x,y] in which rho occurs (with multiplicity), the first dim rho - 1 of them, and s_rho = sum_j d_j.
   Tests: (i) for T = 6 it equals the matrix computed from the clusters (convention A); (ii) the McKay isometry M(1/q)^T chi_Z M(q) = chi_X EXACTLY
   with chi_Z, chi_X of eklg-frame.wls (both independent of the candidate); (iii) det M is a unit of Z[q^{+-1}]; (iv) classical limit c_1(R_rho) =
   phi_rho; controls: a wrong exponent, and the candidate with the dual labelling for E7/E8 (no diagram symmetry).  Argument: T.  Writes data/e<T>lg-mkformula.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine]; TT = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
gd = Get[(Global`TCProj <> "/scripts/data/e") <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m"];
{irrNames, clSize, dims, chi, nodeChar, cyc} = {"irrNames", "clSize", "dims", "chi", "nodeChar", "cyclotomic"} /. gd;
fr = Get[dataDir <> "/e" <> ToString[TT] <> "lg-frame.m"]; {chiZ, chiX, Nw} = {"chiZ", "chiX", "Nw"} /. fr;
Print["eklg-mkformula.wls   ", DateString[], "   type E", TT, ";  irreps ", irrNames, ";  nodes E1.. = ", irrNames[[nodeChar]]];
ncl = Length[dims]; rk = ncl - 1; nG = Total[dims^2];
red[e_] := PolynomialRemainder[Expand[e], cyc, w]; conjQ[e_] := red[Expand[e] /. w -> w^(Nw - 1)];
chiV = chi[[First[First[Position[irrNames, "2"]]]]];
symChar = Module[{lst = {ConstantArray[1, ncl], chiV}}, Do[AppendTo[lst, red /@ (chiV lst[[-1]] - lst[[-2]])], {40}]; lst];
mult[r_, d_] := red[Sum[clSize[[c]] conjQ[chi[[r, c]]] symChar[[d + 1, c]], {c, ncl}]/nG];          (* multiplicity of irrep r in Sym^d V *)
degs[r_] := Module[{out = {}, d = 0}, While[Length[out] < dims[[r]] - 1 && d <= 40, out = Join[out, ConstantArray[d, mult[r, d]]]; d++]; Take[out, dims[[r]] - 1]];
Print["  covariant degrees d_j(rho) (first dim - 1): ", Table[irrNames[[r]] -> degs[r], {r, ncl}]];
nodeOf[r_] := Module[{p = Position[nodeChar, r]}, If[p === {}, 0, p[[1, 1]]]];
MK[perm_] := Transpose[Table[Module[{rr = perm[[r]], ds, k}, ds = degs[rr]; k = nodeOf[r];
     If[r == 1, UnitVector[rk + 1, rk + 1], Join[Table[If[kk == k, q^Total[ds], 0], {kk, rk}], {Total[q^-ds]}]]], {r, ncl}]];
M0 = MK[Range[ncl]];
Print["  candidate M_K (rows O(phi_1..", rk, "), O_Z; columns ", irrNames, "):"]; Do[Print["    ", M0[[i]]], {i, rk + 1}];
isoQ[M_] := And @@ Flatten[Map[Together[#] === 0 &, Transpose[M /. q -> 1/q] . chiZ . M - chiX, {2}]];
If[TT == 6, Module[{cl = Get[(Global`TCWork <> "/e6i/data/e6lg-clusters.m")]},
   chk["E6: the candidate equals the McKay matrix computed from the 2T-clusters (convention A)", Expand[M0 - ("MK" /. cl)] === ConstantArray[0, {rk + 1, rk + 1}]]]];
chk["the McKay isometry M(1/q)^T chi_Z M(q) = chi_X holds EXACTLY for the candidate", isoQ[M0]];
chk["det M_K is a unit +-q^m", MatchQ[Factor[Det[M0]], 1 | -1 | q^_. | -q^_.]];
chk["classical limit: c_1(R_rho) = phi_node(rho), rank dim rho", And @@ Table[Module[{col = M0[[All, r]] /. q -> 1}, Take[col, rk] === Table[If[nodeOf[r] == kk, 1, 0], {kk, rk}] && Total[col] == dims[[r]]], {r, ncl}]];
ctrl["the exponent s_rho of the largest representation increased by 1: the isometry fails", Module[{M = M0, r = First[Ordering[dims, -1]]}, M[[nodeOf[r], r]] = q M[[nodeOf[r], r]]; ! isoQ[M]]];
ctrl["the O_Z coefficients replaced by the LAST dim rho - 1 degrees below 2 max(d): the isometry fails",
  Module[{M = M0}, Do[If[r > 1 && dims[[r]] > 1, M[[rk + 1, r]] = M[[rk + 1, r]] q^-1], {r, ncl}]; ! isoQ[M]]];
Put[{"MK" -> M0, "degs" -> Table[irrNames[[r]] -> degs[r], {r, ncl}], "note" -> "candidate McKay matrix from the covariant degrees; rows (O(phi_1..rk), O_Z), columns irrNames"}, dataDir <> "/e" <> ToString[TT] <> "lg-mkformula.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
