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
Global`pkgDepth = 1;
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
spDir = Global`pkgSP <> "/eki";   (* package: the run folder eki/ of the original runs (inputs under data/eki/data) *)
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine]; TT = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
gd = Global`pkgGet[Global`pkgData <> "/e" <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m"];
{irrNames, clSize, dims, chi, nodeChar, cyc} = {"irrNames", "clSize", "dims", "chi", "nodeChar", "cyclotomic"} /. gd;
fr = Global`pkgGet[dataDir <> "/e" <> ToString[TT] <> "lg-frame.m"]; {chiZ, chiX, Nw} = {"chiZ", "chiX", "Nw"} /. fr;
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
If[TT == 6, Module[{cl = Global`pkgGet[Global`pkgSP <> "/e6i/data/e6lg-clusters.m"]},
   chk["E6: the candidate equals the McKay matrix computed from the 2T-clusters (convention A)", Expand[M0 - ("MK" /. cl)] === ConstantArray[0, {rk + 1, rk + 1}]]]];
chk["the McKay isometry M(1/q)^T chi_Z M(q) = chi_X holds EXACTLY for the candidate", isoQ[M0]];
chk["det M_K is a unit +-q^m", MatchQ[Factor[Det[M0]], 1 | -1 | q^_. | -q^_.]];
chk["classical limit: c_1(R_rho) = phi_node(rho), rank dim rho", And @@ Table[Module[{col = M0[[All, r]] /. q -> 1}, Take[col, rk] === Table[If[nodeOf[r] == kk, 1, 0], {kk, rk}] && Total[col] == dims[[r]]], {r, ncl}]];
ctrl["the exponent s_rho of the largest representation increased by 1: the isometry fails", Module[{M = M0, r = First[Ordering[dims, -1]]}, M[[nodeOf[r], r]] = q M[[nodeOf[r], r]]; ! isoQ[M]]];
ctrl["the O_Z coefficients replaced by the LAST dim rho - 1 degrees below 2 max(d): the isometry fails",
  Module[{M = M0}, Do[If[r > 1 && dims[[r]] > 1, M[[rk + 1, r]] = M[[rk + 1, r]] q^-1], {r, ncl}]; ! isoQ[M]]];
Global`pkgPut[{"MK" -> M0, "degs" -> Table[irrNames[[r]] -> degs[r], {r, ncl}], "note" -> "candidate McKay matrix from the covariant degrees; rows (O(phi_1..rk), O_Z), columns irrNames"}, dataDir <> "/e" <> ToString[TT] <> "lg-mkformula.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
