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
(* asym-c.wls [T0FILE] -- agent asym, step C: NUMERICAL SANITY of the certified enclosures (not part of the proof).
   The "truth": the critical values u_b(t) at t = 8, 10, 12, 15, 20 computed INDEPENDENTLY of the Levi reduction, from the wall system in
   torus coordinates (the tracker's vt-wall.wl): start = the stage-1 track critical points (route2-track.m samples), Newton at 150 digits
   (VTWNewton), re-solved at 210 digits (precision stability).  [Run 1 also called the tracker's point Krawczyk VTWKrawczyk at t = 10:
   its common-exponent fixed-point vectors cannot span the e^{900} dynamic range of the orbit monomials at large t (it is built for the
   small-t DFT line), it failed and the run timed out: logs/asym-c-run1-krawczyk-timeout.log.  It is not used any more.]
   Compared: theta_b = Log[u_b/(kappa_b lambda*_b (1 + c_b))] (principal) against E_b(t) = Epoly_b(e^{-t/2}) from data/asym-bounds-t8.m;
   the lift N_b against the stage-1 continued logs (e6-ref.m, 12 digits).
   Controls (must fall OUTSIDE the enclosure): c_b omitted; c_b with one wrong coefficient; the partner's formula for the C pair;
   the lift N_b + 1; lambda* of the wrong model (A1 <-> A2). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/asym/asym-lib.wl"];
vtB = Global`pkgSP <> "/route2/vtrack/build/";
Global`pkgGet[vtB <> "vt-arith.wl"]; Global`pkgGet[vtB <> "vt-wall.wl"]; Global`pkgGet[vtB <> "e6-def.wl"];
$VTBits = 400;
VTWInit[VTDefGroup[]];
argsC = Rest[$ScriptCommandLine];
bfile = If[Length[argsC] >= 1, Global`pkgArgPath[argsC[[1]]], asymDir <> "/data/asym-bounds-t8.m"];
bd = Global`pkgGet[bfile];
Print["asym-c.wls   ", DateString[], "   bounds file ", bfile, " (t0 = ", bd["t0"], ")"];
achk["C0: the tracker's labels are the asym labels (same order)", VTW["labels"] == labelsA || VTDefLabels == labelsA];

tr = Association[Global`pkgGet[Global`pkgSP <> "/route2/track/route2-track.m"]];
ref = Global`pkgGet[vtB <> "data/e6-ref.m"];
prec = 150;
(* ell^[1]_b(t) at precision p *)
ell1[b_, t_, p_, cOverride_: Automatic] := Module[{cor = cornerOf[b], Qs, r, lv, ph, cb, lls},
   Qs = Table[Qv[k] -> Exp[I Pi marks[[k]]/12] Exp[-ddA[[k]] t], {k, 6}]; r = Exp[I Pi/8] Exp[-t/2];
   lv = bd["level"][cor]; ph = bd["phase"][cor];
   cb = If[cOverride === Automatic, bd["c"][cor], cOverride] /. Qs /. rr -> r;
   lls = bd["logLambdaStar"][cor] /. rr -> r;
   N[lv t + I ph + lls + Log[1 + cb], p]];
Eb[b_, t_] := epAt[bd["bounds"][b]["Epoly"], Exp[-t/2]];
tList = {8, 10, 12, 15, 20}; prec2 = 210;
rows = <||>; rowsOut = {};

asec["C1  the truth at t = 8, 10, 12, 15, 20 (Newton on the torus wall system at 150 and 210 digits)"];
Do[Module[{sm, j, xs, us, pol, pol2, dif},
   j = First[Flatten[Position[tr["samples"][[All, 1]], x_ /; x == t]]];
   sm = tr["samples"][[j]];
   us = sm[[2]]; xs = sm[[3]];
   pol = Table[VTWNewton[t, b, SetPrecision[xs[[b]], 40], prec], {b, 7}];
   achk["C1 t = " <> ToString[t] <> ": Newton converged for all seven labels at " <> ToString[prec] <> " digits", AllTrue[pol, TrueQ[#["ok"]] &]];
   Print["    digits of agreement with the stage-1 values (which carry ~40 digits): ", Round[Min[Accuracy /@ (pol[[All, "u"]]/us - 1)]]];
   pol2 = Table[VTWNewton[t, b, pol[[b, "x"]], prec2], {b, 7}];
   dif = Max[Abs[pol[[All, "u"]]/pol2[[All, "u"]] - 1]];
   Print["    max |u_150/u_210 - 1| = ", sci[dif], ";  precision of the 210-digit u_b: ", Round[Min[Precision /@ pol2[[All, "u"]]]]];
   achk["C1 t = " <> ToString[t] <> ": the 150-digit critical values agree with the 210-digit re-solve to 1e-120", AllTrue[pol2, TrueQ[#["ok"]] &] && dif < 10^-120];
   rows[t] = <|"u" -> pol2[[All, "u"]], "ball" -> None, "ref" -> Select[ref, #[[1]] == t &]|>], {t, tList}];
Global`pkgPut[<|"note" -> "agent asym, asym-c: the critical values u_b(t) (label order 2, 2'', 2', 1, 1', 1'', 3) from Newton on the torus wall system at 210 digits (numerical, not rigorous)",
   "u" -> Association[Table[t -> rows[t]["u"], {t, tList}]]|>, asymDir <> "/data/asym-truth.m"];

asec["C2  theta_b = Log[u_b/(kappa_b lambda*_b (1 + c_b))] against E_b(t)"];
Print["  label   t   |theta_b|      E_b(t)         |theta|/E_b    (E-|theta|)/E   |c_b|          lift n (ref)  |ell_ref - ell1 - 2 pi i N_b - theta_b|"];
Do[Module[{u = rows[t]["u"], ball = rows[t]["ball"], rf = rows[t]["ref"], ellRef},
   ellRef = If[rf === {}, None, rf[[1, 2 ;; 8]] + I rf[[1, 9 ;; 15]]];
   Do[Module[{b = labelsA[[i]], e1, th, E, cabs, nref, dref},
      e1 = ell1[b, t, prec];
      th = Log[u[[i]] Exp[-e1]];                                         (* principal: theta_b *)
      (* the rigorous ball: |u - uc| <= ur  =>  |Log(u/U) - Log(uc/U)| <= (ur/|uc|)/(1 - ur/|uc|) *)
      E = Eb[b, t];
      cabs = Abs[N[bd["c"][cornerOf[b]] /. Table[Qv[k] -> Exp[I Pi marks[[k]]/12] Exp[-ddA[[k]] t], {k, 6}] /. rr -> Exp[I Pi/8] Exp[-t/2], 30]];
      {nref, dref} = If[ellRef === None, {None, None}, Module[{n = Round[(Im[ellRef[[i]]] - Im[e1])/(2 Pi)]}, {n, Abs[ellRef[[i]] - e1 - 2 Pi I liftN[b] - th]}]];
      Print["  ", StringPadRight[b, 5], " ", StringPadLeft[ToString[t], 3], "   ", StringPadRight[sci[Abs[th]], 15], StringPadRight[sci[E], 16], StringPadRight[sci[Abs[th]/E], 15], StringPadRight[sci[(E - Abs[th])/E], 15],
       StringPadRight[sci[cabs], 16], StringPadRight[ToString[nref], 16], sci[dref]];
      achk["C2 " <> b <> " t = " <> ToString[t] <> ": the truth lies in the enclosure, |theta_b| <= E_b(t) (210-digit Newton value)", Abs[th] <= E];
      achk["C2 " <> b <> " t = " <> ToString[t] <> ": the enclosure resolves the first correction: E_b(t) < |c_b(t)|/10", E < cabs/10];
      If[nref =!= None, achk["C2 " <> b <> " t = " <> ToString[t] <> ": the stage-1 continued log has lift N_b = " <> ToString[liftN[b]] <> ": |ell_ref - (ell1 + 2 pi i N_b + theta_b)| < 1e-8 (ref: 12 digits)", nref == liftN[b] && dref < 10^-8]];
      AppendTo[rowsOut, {b, t, Abs[th], E, cabs, nref}];
      (* ---- controls ---- *)
      Module[{cor = cornerOf[b], thNoC, thWrong, cWrong},
       thNoC = Log[u[[i]] Exp[-ell1[b, t, prec, 0]]];
       actrl["C3 " <> b <> " t = " <> ToString[t] <> ": without c_b the value falls outside the enclosure", Abs[thNoC] > E];
       cWrong = Switch[cor, "C-", -rr (2 Qv[2] + Qv[4] + Qv[6]), "C+", rr (2 Qv[2] + Qv[4] + Qv[6]), "E12", -Qv[1]/2 - Qv[2], "E45", -Qv[4] - Qv[5]/2, "p1", -Qv[1], "p6", -Qv[6], "p5", -Qv[5]];
       thWrong = Log[u[[i]] Exp[-ell1[b, t, prec, cWrong]]];
       actrl["C3 " <> b <> " t = " <> ToString[t] <> ": with a wrong coefficient in c_b (" <> ToString[InputForm[cWrong]] <> ") it falls outside", Abs[thWrong] > E]]],
    {i, 7}];
   (* C pair swapped; lift + 1; wrong lambda* *)
   Module[{i1 = 4, i3 = 7, th13, th31},
    th13 = Log[u[[i3]] Exp[-ell1["1", t, prec]]]; th31 = Log[u[[i1]] Exp[-ell1["3", t, prec]]];
    actrl["C3 t = " <> ToString[t] <> ": the C pair swapped (u_3 against the enclosure of 1, u_1 against that of 3) falls outside", Abs[th13] > Eb["1", t] && Abs[th31] > Eb["3", t]]];
   Module[{i = 2, th},    (* label 2'' with the A2 constant 4/27 in place of -1/4 *)
    th = Log[u[[i]] Exp[-(ell1["2''", t, prec] - (-Log[4] + I Pi) + Log[4/27])]];
    actrl["C3 t = " <> ToString[t] <> ": label 2'' with lambda* = 4/27 (the A2 constant) falls outside", Abs[th] > Eb["2''", t]]];
   If[ellRef =!= None, Module[{i = 7},
     actrl["C3 t = " <> ToString[t] <> ": the lift N_3 + 1 falls outside (the continued log determines the lift)", Abs[ellRef[[i]] - ell1["3", t, prec] - 2 Pi I (liftN["3"] + 1)] > Eb["3", t]]]]],
  {t, tList}];

asec["C4  sharpness (|theta_b|/E_b) and the widths of the enclosures"];
Do[Module[{sel = Select[rowsOut, #[[1]] == b &]},
   Print["  ", StringPadRight[b, 5], " max |theta|/E_b over t = ", tList, ": ", sci[Max[sel[[All, 3]]/sel[[All, 4]]]], ";  E_b/|c_b| at t = 20: ", sci[Last[sel][[4]]/Last[sel][[5]]]]],
  {b, labelsA}];
aSummaryExit[];
