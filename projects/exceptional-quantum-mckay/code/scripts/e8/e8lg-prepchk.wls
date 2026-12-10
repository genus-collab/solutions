(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-prepchk.wls : cross-check of the (mu, Lambda) Taylor data of e8-prep.m against the shifted-point computations
   e8-hess.m (Lambda = +-2) and e8-cubic.m, for all 36 pairs and 120 triples including the indices 3 (u3-derivatives
   are -d_Lambda).  The two computations weight the rows differently (u3-exponent grading at cfpt versus ustar = cfpt -+ 2 e3
   with the parity trick), so agreement is a strong control of both.  Exit code 1 on failure. *)
$HistoryLength = 0;
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
cd0 = Get[dataDir <> "/curveE8-op.m"]; pr = Get[dataDir <> "/e8-prep.m"]; hs = Get[dataDir <> "/e8-hess.m"]; cb = Get[dataDir <> "/e8-cubic.m"];
{Pe0, d} = {"Pe", "d"} /. cd0; {D1, H2, C3} = {"D1", "H2", "C3"} /. pr; Hs = "H" /. hs; C3s = "C3" /. cb;
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
D1get[i_] := If[i == 3, -D[PLam0, Lam], Select[D1, #[[1]] == i &][[1, 2]]];
H2get[i_, j_] := Module[{s = Sort[{i, j}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 2, D[PLam0, {Lam, 2}], n3 == 1, -D[D1get[o[[1]]], Lam], True, Select[H2, #[[1]] == s[[1]] && #[[2]] == s[[2]] &][[1, 3]]]];
C3get[i_, j_, k_] := Module[{s = Sort[{i, j, k}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 3, -D[PLam0, {Lam, 3}], n3 == 2, D[D1get[o[[1]]], {Lam, 2}], n3 == 1, -D[H2get[o[[1]], o[[2]]], Lam], True, Select[C3, #[[1 ;; 3]] == s &][[1, 4]]]];
Hsget[i_, j_, L0_] := Module[{p = Select[Hs, #[[1]] == Min[i, j] && #[[2]] == Max[i, j] &]}, p[[1, If[L0 == 2, 3, 4]]]];
Csget[i_, j_, k_, L0_] := Module[{s = Sort[{i, j, k}], p}, p = Select[C3s, #[[1 ;; 3]] == s &]; p[[1, If[L0 == 2, 4, 5]]]];
check["the data have 7 first, 28 second and 84 third derivatives", Length[D1] == 7 && Length[H2] == 28 && Length[C3] == 84];
badH = Select[Flatten[Table[{i, j, L0, Expand[(H2get[i, j] /. Lam -> L0) - Hsget[i, j, L0]] === 0}, {i, 8}, {j, i, 8}, {L0, {2, -2}}], 2], ! #[[4]] &];
check["cross-check: H_{ij}(mu, Lambda) at Lambda = +2 and -2 equals e8-hess.m for all 36 pairs (including those with u3)", badH === {}];
If[badH =!= {}, Print["  mismatches (i, j, Lambda0): ", badH[[All, 1 ;; 3]]]];
badC = Select[Flatten[Table[{i, j, k, L0, Expand[(C3get[i, j, k] /. Lam -> L0) - Csget[i, j, k, L0]] === 0}, {i, 8}, {j, i, 8}, {k, j, 8}, {L0, {2, -2}}], 3], ! #[[5]] &];
check["cross-check: C_{ijk}(mu, Lambda) at Lambda = +2 and -2 equals e8-cubic.m for all 120 triples (including those with u3)", badC === {}];
If[badC =!= {}, Print["  mismatches (i, j, k, Lambda0): ", badC[[All, 1 ;; 4]]]];
check["control: a perturbed entry is detected (H_{77}(mu, 2) + 1 differs from e8-hess.m)", Expand[(H2get[7, 7] /. Lam -> 2) + 1 - Hsget[7, 7, 2]] =!= 0];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
