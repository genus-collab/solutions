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
(* vf6-pl.wls -- agent verify, link F6, part 3: the t = 0 hypotheses of the Picard-Lefschetz lemma (exact).
   At t = 0 the lift of Part B's ray-k path is X'_k - u v (weight omega_-), u running over (-inf, -1/20] + the upper semicircle |u| = 1/20 +
   [1/20, inf) for even k, and over the real line for odd k; Lambda = (-1)^k 2 cosh 6u.
   P1  for every root beta and every k: beta.q_k in (1/24) Z, |<beta, v>| <= 3 (so |u <beta, v>| <= 3/20 < 2 pi/24 on the semicircle).
   P2  every beta in Phi_*(k) has <beta, v> != 0; so on the t = 0 path the lift meets a wall only at u = 0 (odd rays), never on the detour.
   P3  the t = 0 Lambda-image of the detoured path lies in U = {Re((-1)^k Lambda) > 1} (simply connected, without 0 and without the other
       cluster), and stays at distance >= 2 (cosh(3/10) cos(3/10) - 1)... from Lambda0 only on the arc; U contains [Lambda0, (-1)^k inf).
   P4  Part B's code detours exactly the even rays (code-line match). *)
SP = Global`pkgSP <> "/";
npass = 0; nfail = 0; nctl = 0; nctlDet = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, detected_, info_: ""] := (nctl++; If[TrueQ[detected], nctlDet++; Print["CONTROL detected:     ", name, "  ", info], nfail++; Print["FAIL CONTROL NOT detected: ", name, "  ", info]]);
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"]; cart = "Cart" /. gd;
reflR[b_, j_] := b - (cart . b)[[j]] UnitVector[6, j];
orbitOf[v0_] := Module[{seen = {v0}, front = {v0}, new},
   While[front =!= {}, new = Complement[Union[Flatten[Table[reflR[#, j] & /@ front, {j, 6}], 1]], seen]; seen = Union[seen, new]; front = new]; seen];
roots = orbitOf[UnitVector[6, 1]]; pos = Select[roots, AllTrue[#, # >= 0 &] &]; marks = First[MaximalBy[pos, Total]];
xv = cart . {0, -1, 0, -1, 0, -1}; qk[k_] := (-marks + (2 k + 1) xv)/24;
piLo = 3141592653589793238462643383279/10^30;
chk["P1 beta.q_k in (1/24) Z for all 72 roots and k = 0..11", AllTrue[Flatten[Table[24 (# . qk[k]) & /@ roots, {k, 0, 11}]], IntegerQ]];
mx = Max[Abs[# . xv] & /@ roots];
chk["P1 max over roots |<beta, v>| = 3, so on |u| = 1/20: |u <beta, v>| <= 3/20 < 2 pi/24 (exact with a rational lower bound of pi)", mx == 3 && 3/20 < 2 piLo/24, ToString[mx]];
chk["P2 every beta in Phi_*(k) (all of them, m = 0 included) has <beta, v> != 0, k = 0..11",
  AllTrue[Range[0, 11], Function[k, AllTrue[Select[pos, IntegerQ[# . qk[k]] &], # . xv != 0 &]]]];
(* P2 consequence on the semicircle: u <beta, v> = 2 pi i (beta.q_k - n) has no solution with |u| = 1/20: the right side is 0 (then u = 0) or has modulus >= 2 pi/24 *)
chk["P2 on the semicircle no wall is met: for beta in Phi_*(k) the equation forces u = 0; for beta not in Phi_*(k), |2 pi (beta.q_k - n)| >= 2 pi/24 > 3/20",
  AllTrue[Range[0, 11], Function[k, AllTrue[Select[roots, ! IntegerQ[# . qk[k]] &], Min[Abs[# . qk[k] - Round[# . qk[k]]]] >= 1/24 &]]]];
(* P3: on the arc u = e^{i phi}/20, (-1)^k Lambda = 2 cosh 6u; Re(2 cosh(a + i b)) = 2 cosh a cos b >= 2 cos(3/10) > 1; and |Lambda - Lambda0| <= 2 (cosh(3/10) - 1) < 1/10 *)
chk["P3 on the arc 6u = a + i b with |6u| = 3/10: Re((-1)^k Lambda) = 2 cosh a cos b >= 2 (1 - (3/10)^2/2) = 191/100 > 1 (cos x >= 1 - x^2/2), and |Lambda - Lambda0| = 2 |cosh 6u - 1| <= 2 (cosh(3/10) - 1) <= 2 (9/200)/(1 - 9/1200) = 108/1191 < 1/10 (exact rationals)",
  2 (1 - (3/10)^2/2) > 1 && 2 ((3/10)^2/2)/(1 - (3/10)^2/12) < 1/10];
rays = Global`pkgImport[SP <> "e6i/e6lg-rays.wls", "Text"];
chk["P4 Part B detours exactly the even rays (If[EvenQ[k], three NIntegrate pieces with the semicircle, the straight ray otherwise])",
  StringContainsQ[rays, "If[EvenQ[k],"] && StringContainsQ[rays, "NIntegrate[f[dl Exp[I side phi]] I side dl Exp[I side phi], {phi, Pi, 0}"] &&
   StringContainsQ[rays, "NIntegrate[f[u], {u, -Umax, 0, Umax}, Evaluate[Sequence @@ opts]]]]"]];
ctl["P1-c a detour of radius 3/10 (Part B's own control radius) would allow |u <beta, v>| = 9/10 > 2 pi/24", ! (9/10 < 2 piLo/24)];
ctl["P2-c with v replaced by -(alpha_2 + alpha_4) some root of some Phi_*(k) has pairing 0 (the P2 test is not vacuous)", ! AllTrue[Range[0, 11], Function[k, AllTrue[Select[pos, IntegerQ[# . qk[k]] &], # . (cart . {0, -1, 0, -1, 0, 0}) != 0 &]]]];
Print[""]; Print["SUMMARY vf6-pl: ", npass, " PASS, ", nfail, " FAIL; controls detected ", nctlDet, " of ", nctl];
