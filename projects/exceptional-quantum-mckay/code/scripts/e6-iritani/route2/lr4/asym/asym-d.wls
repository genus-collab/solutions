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
(* asym-d.wls [BOUNDSFILE] -- agent asym, step D.
   D1  the RIGOROUS matching function asymMatch (asym-match.wl) that links the lemma to the tracker's certificate at a time t1 in [t0, T0]:
       exercised on pseudo-balls built from the 210-digit truth of asym-c (numerical stand-ins for the tracker's certified balls; the
       survey output replaces them).  Controls: labels 1 and 3 swapped; a ball shifted by 2 pi i (wrong lift).
   D2  COROLLARY (certified, exact rationals): for every t >= t0 there is NO same-argument event, i.e. Im(ell_a - ell_b) is never in 2 pi Z,
       for all 21 pairs; for the five pairs whose limiting difference is in 2 pi Z the sign of Im(ell_a - ell_b) - (limit) is fixed.
       Im ell_b = I_b + Im phi_b + Im theta_b, with I_b = Im<kv_b, xi> + arg lambda*_b(limit) + 2 pi N_b (exact multiple of pi/6),
       phi_b = Log(1 + c_b) (+ 2 Log(1 -+ r) at C), |theta_b| <= E_b.   Bounds used (all increasing in ep, so checked at ep0):
         |Log(1 + c) - c| <= |c|^2/(2 (1 - |c|)),  |2 Log(1 -+ r)| <= 2 ep/(1 - ep),  4 Im artanh(r) >= 4 ep sin(pi/8) - 4 ep^3/(1 - ep^2),
         sin(pi/6) = 1/2, 1/4 < sin(pi/12), 3/8 < sin(pi/8) (exact certificates), pi > 3.  Along d: Im Q_k = sin(pi marks_k/12) delta^dd_k. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/asym/asym-lib.wl"];
vtB = Global`pkgSP <> "/route2/vtrack/build/";
Global`pkgGet[vtB <> "vt-arith.wl"];
VTArith`$VTBits = 400;
Global`pkgGet[asymDir <> "/asym-match.wl"];
argsD = Rest[$ScriptCommandLine];
bd = Global`pkgGet[If[Length[argsD] >= 1, Global`pkgArgPath[argsD[[1]]], asymDir <> "/data/asym-bounds-t8.m"]];
ep0 = bd["ep0"]; t0 = bd["t0"];
Print["asym-d.wls   ", DateString[], "   t0 = ", t0, ", ep0 = ", ep0];

asec["D1  asymMatch on pseudo-balls from the 210-digit truth (t1 = 10, 15, 20)"];
truth = Global`pkgGet[asymDir <> "/data/asym-truth.m"];
ell1N[b_, t_, p_] := Module[{cor = bd["corner"][b], Qs, r},
   Qs = Table[Qv[k] -> Exp[I Pi marks[[k]]/12] Exp[-ddA[[k]] t], {k, 6}]; r = Exp[I Pi/8] Exp[-t/2];
   N[bd["level"][cor] t + I bd["phase"][cor] + (bd["logLambdaStar"][cor] /. rr -> r) + Log[1 + (bd["c"][cor] /. Qs /. rr -> r)], p]];
Do[Module[{u = truth["u"][t1], ells, balls, m, mSw, mSh, ballsSw, ballsSh},
   (* the continued log of the truth: ell1 + 2 pi i N_b + theta_b (theta_b principal) *)
   ells = Table[Module[{b = labelsA[[i]], e1 = ell1N[labelsA[[i]], t1, 150]}, e1 + 2 Pi I liftN[b] + Log[u[[i]] Exp[-e1]]], {i, 7}];
   balls = Map[{Rationalize[Re[#], 10^-130] + I Rationalize[Im[#], 10^-130], 10^-100} &, ells];
   m = asymMatch[bd, t1, balls];
   Print["  t1 = ", t1, ": ", Table[{r["label"], r["own"], r["others"], r["lift"], sci[r["E"]], sci[r["myRadius"]]}, {r, m["labels"]}]];
   achk["D1 t1 = " <> ToString[t1] <> ": asymMatch certifies label and lift of all seven pseudo-balls (own, others, lift)", m["ok"]];
   ballsSw = ReplacePart[balls, {4 -> balls[[7]], 7 -> balls[[4]]}];
   mSw = asymMatch[bd, t1, ballsSw];
   actrl["D1 t1 = " <> ToString[t1] <> ": labels 1 and 3 swapped are rejected", ! mSw["ok"] && ! mSw["labels"][[4]]["others"]];
   ballsSh = ReplacePart[balls, 2 -> {balls[[2, 1]] + 2 I 355/113, balls[[2, 2]]}];
   mSh = asymMatch[bd, t1, ballsSh];
   actrl["D1 t1 = " <> ToString[t1] <> ": label 2'' shifted by 2 pi i (wrong lift) is rejected", ! mSh["ok"] && ! mSh["labels"][[2]]["lift"]]],
  {t1, {10, 15, 20}}];

asec["D2  COROLLARY: no same-argument events for t >= t0"];
(* exact certificates for the trigonometric constants *)
achk["D2: 1/4 < sin(pi/12): sin^2(pi/12) = (2 - sqrt 3)/4 > 1/16 <=> sqrt 3 < 7/4 <=> 3 < 49/16", 3 < 49/16];
achk["D2: 3/8 < sin(pi/8): sin^2(pi/8) = (2 - sqrt 2)/4 > 9/64 <=> sqrt 2 < 23/16 <=> 2 < 529/256", 2 < 529/256];
achk["D2: pi > 3 (exact lower end of the VTArith Machin ball of pi)", Re[VTArith`bPi[][[1]]] - VTArith`bPi[][[2]] > 3];
(* limiting imaginary parts in units of pi/6 *)
Iinf = <|"2" -> 19, "2''" -> 7, "2'" -> 7, "1" -> -22, "1'" -> 12, "1''" -> 12, "3" -> 14|>;
achk["D2: I_b = Im<kv_b, xi> + arg lambda*_b + 2 pi N_b (units pi/6) = 19, 7, 7, -22, 12, 12, 14",
  AllTrue[labelsA, 6 (bd["phase"][bd["corner"][#]]/Pi + If[MemberQ[{"E12", "E45", "p6"}, bd["corner"][#]], 1, 0] + 2 liftN[#]) == Iinf[#] &]];
Eup[b_] := epAt[bd["bounds"][b]["Epoly"], ep0];                                  (* E_b(t) <= E_b(t0) for t >= t0 *)
cMaj[b_] := majPoly[bd["c"][bd["corner"][b]], Append[Table[{Qv[k], 1, 2 ddA[[k]]}, {k, 6}], {rr, 1, 1}]];   (* |c_b| <= ep-poly *)
phiBar[b_] := Module[{c0 = epAt[cMaj[b], ep0]}, c0/(1 - c0) + If[MemberQ[{"C-", "C+"}, bd["corner"][b]], 2 ep0/(1 - ep0), 0]];
pairs = Subsets[labelsA, {2}];
degen = Select[pairs, Mod[Iinf[#[[1]]] - Iinf[#[[2]]], 12] == 0 &];
Print["  pairs with limiting Im difference in 2 pi Z: ", degen];
achk["D2: exactly the five pairs (2,2''), (2,2'), (2'',2'), (1',1''), (1,3) are degenerate", Sort[Sort /@ degen] == Sort[Sort /@ {{"2", "2''"}, {"2", "2'"}, {"2''", "2'"}, {"1'", "1''"}, {"1", "3"}}]];
(* non-degenerate pairs: distance of the limit to 2 pi Z is >= 2 units = pi/3 > 1 *)
Module[{nd = Complement[pairs, degen], dmin, worst},
  dmin = Min[Table[Module[{d = Mod[Iinf[p[[1]]] - Iinf[p[[2]]], 12]}, Min[d, 12 - d]], {p, nd}]];
  worst = Max[Table[phiBar[p[[1]]] + phiBar[p[[2]]] + Eup[p[[1]]] + Eup[p[[2]]], {p, nd}]];
  Print["  non-degenerate pairs: min distance of the limit to 2 pi Z = ", dmin, " x pi/6;  max (|phi_a| + |phi_b| + E_a + E_b) = ", sci[worst]];
  achk["D2: every non-degenerate pair: |Im(ell_a - ell_b) - 2 pi n| >= dmin pi/6 - (|phi_a| + |phi_b| + E_a + E_b) > 0 for all n, t >= t0 (pi/6 > 1/2)",
   dmin >= 2 && dmin (1/2) - worst > 0]];
(* degenerate pairs: the leading term and its sign; everything divided by its ep-order, increasing remainders checked at ep0 *)
Module[{d = ep0^2, e = ep0, res = {}},
  (* (2'', 2'): Im(phi_2'' - phi_2') <= -(1 + sin(pi/12)/2) delta + delta^2 + delta^3/2 + |c_2''|^2/(2(1-|c_2''|)) + |c_2'|^2/(2(1-|c_2'|)) <= -delta [1 - ...] *)
  Module[{c1 = (5/2) d, c2 = 2 d^2 + d^3/2, val},
   val = 1 - d - d^2/2 - (c1^2/(2 (1 - c1)) + c2^2/(2 (1 - c2)))/d - (Eup["2''"] + Eup["2'"])/d;
   AppendTo[res, {"(2'', 2'): Im(ell_2'' - ell_2') < 0", val}]];
  (* (1', 1''): Im(phi_1' - phi_1'') >= (3/2) sin(pi/12) (delta - delta^3) - ... >= delta [3/8 (1 - delta^2) - ...] *)
  Module[{c1 = (3/2) d^3, c2 = (3/2) d, val},
   val = (3/8) (1 - d^2) - (c1^2/(2 (1 - c1)) + c2^2/(2 (1 - c2)))/d - (Eup["1'"] + Eup["1''"])/d;
   AppendTo[res, {"(1', 1''): Im(ell_1' - ell_1'') > 0", val}]];
  (* (2, 2''): Im(phi_2 - phi_2'') >= (1 + sin(pi/12)/2) delta - delta^4 - ... *)
  Module[{c1 = 2 d^4, c2 = (5/2) d, val},
   val = 1 - d^3 - (c1^2/(2 (1 - c1)) + c2^2/(2 (1 - c2)))/d - (Eup["2"] + Eup["2''"])/d;
   AppendTo[res, {"(2, 2''): Im(ell_2 - ell_2'') - 2 pi > 0", val}]];
  (* (2, 2'): Im(phi_2 - phi_2') >= delta^2 + (1/2) sin(pi/12) delta^3 - delta^4 - ... >= delta^2 [1 - delta^2 - ...] *)
  Module[{c1 = 2 d^4, c2 = 2 d^2 + d^3/2, val},
   val = 1 - d^2 - (c1^2/(2 (1 - c1)) + c2^2/(2 (1 - c2)))/d^2 - (Eup["2"] + Eup["2'"])/d^2;
   AppendTo[res, {"(2, 2'): Im(ell_2 - ell_2') - 2 pi > 0", val}]];
  (* (1, 3): Im(phi_1 - phi_3) = 4 Im artanh(r) + Im(Log(1+c_1) - Log(1+c_3)) >= ep [4 (3/8) - 4 ep^2/(1 - ep^2) - 2 cC/(ep (1 - cC))] - E_1 - E_3 *)
  Module[{cC = e (e^2 + e^4 + e^8), val},
   val = 4 (3/8) - 4 e^2/(1 - e^2) - 2 cC/(e (1 - cC)) - (Eup["1"] + Eup["3"])/e;
   AppendTo[res, {"(1, 3): Im(ell_1 - ell_3) + 6 pi > 0", val}]];
  Do[Print["  ", r[[1]], ":  normalised margin at ep0 = ", sci[r[[2]]]]; achk["D2: " <> r[[1]] <> " for all t >= t0 (normalised margin > 0 at ep0; the subtracted terms increase with ep)", r[[2]] > 0], {r, res}];
  (* and the degenerate differences stay within (-pi, pi) of their limit, so no other lift n can occur *)
  achk["D2: for the degenerate pairs, |Im(ell_a - ell_b) - limit| <= |phi_a| + |phi_b| + E_a + E_b < pi (only n = limit/2pi could occur, and it is excluded by the sign)",
   Max[Table[phiBar[p[[1]]] + phiBar[p[[2]]] + Eup[p[[1]]] + Eup[p[[2]]], {p, degen}]] < 3]];
(* control: with lambda*_2' replaced by the A2 constant 4/27 (arg 0 instead of pi), the pair (2'', 2') would no longer be degenerate:
   the degenerate list must change (the classification is not vacuous) *)
Module[{I2 = ReplacePart[Iinf, "2'" -> 7 - 6]},
  actrl["D2: a wrong limiting argument for 2' (lambda* = 4/27) changes the set of degenerate pairs", Sort[Sort /@ Select[pairs, Mod[I2[#[[1]]] - I2[#[[2]]], 12] == 0 &]] =!= Sort[Sort /@ degen]]];
aSummaryExit[];
