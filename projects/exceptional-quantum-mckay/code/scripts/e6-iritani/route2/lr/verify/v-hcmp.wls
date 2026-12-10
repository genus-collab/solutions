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
(* v-hcmp.wls (agent verify, 29 Sep 2026): the ALL-h TEST of the derived large-radius coefficients against actual thimble integrals at exponents h other
   than the production h = -1/50 - i (the cluster data exist only there).  For every data/hthim-<tag>-t<t>-<tagH>.m (v-hthim.wls: agent classes' recipe,
   fix3 package, with the requested h) it compares the numerical canonical thimble T_b(t; h) with the leading prediction
       T_b ~ sum_p M_bp(h) J_p + M_b,1C(h) J_1C + M_b,omega(h) J_omega,
   M from v-assemble (= R^{-1} A^{-1}_pred(B), derived), J_p = z e^{(h/2)<lambda_p,X>}, J_1C = z e^{(h/2)<lambda_C,X>}, J_omega = -<alpha_3,X> e^{(h/2)<lambda_C,X>},
   X = xi + t d.  Deviation measure: dev = |T_num - T_pred| / max_c |M_bc J_c| (the largest single term of the prediction).
   A PRIORI tolerance (fixed before any h != h1 result was seen): dev < 1e-2 at t = 10 (model error orders: at most ~20 corner pieces per string, each
   with relative error <= delta t = 4.5e-4 at t = 10).  Calibration (printed, informative): the same deviation at h1, t = 10 from the cluster data
   (T = R^{-1} Pi of e6-ray-periods.m) and from this bundle's own low-precision run of T[1] at h1 (a check of the integrator settings).
   Controls (must miss by more than 5e-2): labelling A; trop-c's eps_{1'}; the coefficients frozen at h1 (tests the h-dependence); G1 <-> G2 exchanged. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr/verify";
Print["v-hcmp.wls  ", DateString[]];
va = Global`pkgGet[myDir <> "/data/v-assemble.m"]; ML = va["Mthimble"]; Rsym = va["R"];
tg = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-target.m"]; CTA = tg["CtargetA"];
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"]; marks = "marks" /. gd;
labels = {"1", "1'", "1''", "3", "2", "2'", "2''"}; tagOf[l_] := StringReplace[l, "'" -> "p"];
dd = {1, 1, 1, 2, 3, 4}; aXi = -2 Pi I marks/24;
G1 = Gamma[h] Gamma[-2 h]/Gamma[-h]; G2 = Gamma[2 h] Gamma[-3 h]/Gamma[-h]; Gcol = {G1, G2, G1, G2, G1};
Hs = HarmonicNumber[-1 - h];
(* the terms M_bc J_c of the prediction; Mrow in Laurent units: P columns (units G_p/z), col 6 = z x 1_C entry, col 7 = omega entry *)
terms[Mrow_, hv_, tv_, gcol_: Automatic] := Module[{x = aXi + tv dd, zv = 2/hv, qv = Exp[I Pi hv], gc = If[gcol === Automatic, Gcol, gcol], Jp, J1C, Jom},
   Jp = Table[zv Exp[(hv/2) lamP[[p]] . x], {p, 5}]; J1C = zv Exp[(hv/2) lamC . x]; Jom = -x[[3]] Exp[(hv/2) lamC . x];
   N[Join[Table[(Mrow[[p]] /. q -> qv) (gc[[p]] /. h -> hv)/zv Jp[[p]], {p, 5}], {(Mrow[[6]] /. {q -> qv, h -> hv})/zv J1C, (Mrow[[7]] /. q -> qv) Jom}], 40]];
dev[Tn_, tr_] := Abs[Tn - Total[tr]]/Max[Abs[tr]];
Jfun[c_, hv_, tv_] := Module[{x = aXi + tv dd, zv = 2/hv}, N[Which[c <= 5, zv Exp[(hv/2) lamP[[c]] . x], c == 6, zv Exp[(hv/2) lamC . x], True, -x[[3]] Exp[(hv/2) lamC . x]], 40]];
rowFromC[c_] := Join[c[[1 ;; 5]], {2 c[[6]] Hs + Pi c[[7]], c[[6]]}];
MA = Table[rowFromC[CTA[[b]]], {b, 7}];

section["calibration at the production h1 = -1/50 - i, t = 10 (cluster data, T = R^{-1} Pi)"];
rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"]; perRay = "perRay" /. rp; h1 = "h" /. rp;
Tclus[tv_] := Module[{Pi7 = Table[With[{s = SelectFirst["samples" /. perRay[[k + 1]], #["t"] == tv &]}, s["period"]], {k, 0, 6}]},
   LinearSolve[N[Rsym /. q -> Exp[I Pi h1], 60], Pi7]];
calib = Module[{T10 = Tclus[10]}, Association[Table[labels[[b]] -> dev[T10[[b]], terms[ML[[b]], h1, 10]], {b, 7}]]];
Print["  leading-order deviation of the cluster thimbles at h1, t = 10: ", Table[labels[[b]] <> " " <> e2[calib[labels[[b]]]], {b, 7}]];
Module[{f = myDir <> "/data/hthim-1-t10-h1.m", d, Tc},
 If[FileExistsQ[f], d = Global`pkgGet[f]; Tc = Tclus[10][[1]];
  Print["  this bundle's low-precision T[1](t = 10, h1) (prec ", d["prec"], ", tol 1e-", d["tol"], ") against the cluster value: relative ", e2[Abs[d["T"] - Tc]/Abs[Tc]]];
  chk["the low-precision integrator settings reproduce the cluster thimble T[1](10) at h1 to 1e-8", Abs[d["T"] - Tc]/Abs[Tc] < 10^-8]]];

section["the thimbles at h != h1"];
files = FileNames["hthim-*.m", myDir <> "/data"];
results = {};
Do[Module[{d = Global`pkgGet[f], b, hv, tv, tr, dv, dvA, dvFrozen, dvG, dvEps, rel},
   hv = d["h"]; tv = d["t"]; b = First[Flatten[Position[labels, d["label"]]]];
   If[hv === h1, Continue[]];
   tr = terms[ML[[b]], hv, tv];
   dv = dev[d["T"], tr]; rel = Abs[d["T"] - Total[tr]]/Abs[Total[tr]];
   dvA = dev[d["T"], terms[MA[[b]], hv, tv]];
   dvFrozen = dev[d["T"], Module[{t0 = terms[ML[[b]], h1, tv]},
       (* the coefficients M_bc at h1, times the J functions at h *)
       Table[(t0[[c]]/Jfun[c, h1, tv]) Jfun[c, hv, tv], {c, 7}]]];
   dvG = dev[d["T"], terms[ML[[b]], hv, tv, {G2, G1, G2, G1, G2}]];
   dvEps = If[d["label"] === "1'", dev[d["T"], -tr], None];
   Print["  T[", d["label"], "] t = ", tv, ", h = ", ts[hv], " (prec ", d["prec"], ", tol 1e-", d["tol"], ", ", d["nodes"], " nodes, ", Round[d["time"]], " s):"];
   Print["     T_num = ", N[d["T"], 12], ";  T_pred = ", N[Total[tr], 12], ";  largest term ", e2[Max[Abs[tr]]], ";  term sizes / largest: ", e2 /@ (Abs[tr]/Max[Abs[tr]])];
   Print["     dev = ", e2[dv], " (relative to |T_pred|: ", e2[rel], ");  calibration at h1: ", e2[calib[d["label"]]],
    ";  controls: labelling A ", e2[dvA], ", coefficients frozen at h1 ", e2[dvFrozen], ", G1 <-> G2 ", e2[dvG], If[dvEps =!= None, ", eps_1' = -1 " <> e2[dvEps], ""]];
   (* added after run 2, INFORMATIVE ONLY (not a check; the pre-set control threshold 5e-2 is unchanged): control deviation / observed deviation *)
   Print["     (post-hoc, informative) discrimination ratios control/dev: labelling A ", e2[dvA/dv], ", frozen ", e2[dvFrozen/dv], ", G1 <-> G2 ", e2[dvG/dv]];
   chk["T[" <> d["label"] <> "] at h = " <> ts[hv] <> ", t = " <> ts[tv] <> ": the derived coefficients predict the numerical thimble, dev < 1e-2", dv < 10^-2];
   If[Simplify[MA[[b]] - ML[[b]]] =!= ConstantArray[0, 7], ctrl["T[" <> d["label"] <> "]: labelling A misses by more than 5e-2", dvA > 5 10^-2]];
   ctrl["T[" <> d["label"] <> "]: coefficients frozen at h1 miss by more than 5e-2", dvFrozen > 5 10^-2];
   ctrl["T[" <> d["label"] <> "]: G1 <-> G2 exchanged misses by more than 5e-2", dvG > 5 10^-2];
   If[dvEps =!= None, ctrl["T[1']: trop-c's eps = -1 misses by more than 5e-2", dvEps > 5 10^-2]];
   AppendTo[results, <|"label" -> d["label"], "h" -> hv, "t" -> tv, "T" -> d["T"], "pred" -> Total[tr], "dev" -> dv, "devA" -> dvA, "devFrozen" -> dvFrozen, "devG" -> dvG, "calibH1" -> calib[d["label"]]|>]],
  {f, files}];
section["OUT-OF-SAMPLE: thimble paths in non-canonical classes (one bend flipped; v-flip.wls predictions from the same rules)"];
flipRes = {};
If[FileExistsQ[myDir <> "/data/v-flip.m"],
 Module[{vf = Global`pkgGet[myDir <> "/data/v-flip.m"], ff = FileNames["flipthim-*.m", myDir <> "/data"]},
  Do[Module[{d = Global`pkgGet[f], key, pr, b, hv, tv, tr, trCan, sgn, dv, dvCan},
     key = d["label"] <> "-flip" <> ToString[d["flip"]];
     If[! KeyExistsQ[vf, key], Print["  no prediction for ", key]; Continue[]];
     pr = vf[key]; hv = d["h"]; tv = d["t"];
     (* the half of the raw value: identified by its tail coefficient against the rules' final root (eps = +1 at the canonical start) *)
     sgn = d["A"]/pr["Aend"];
     Print["  ", key, " t = ", tv, ", h = ", ts[hv], ": raw tail A = ", d["A"], ", rules' A_end (eps = +1) = ", pr["Aend"], " -> half ", sgn, " (", d["nodes"], " nodes, ", Round[d["time"]], " s)"];
     chk[key <> ": the numerical tail coefficient is +-(the rules' A_end) (the transported frame reaches infinity correctly)", MemberQ[{1, -1}, sgn]];
     tr = terms[Join[pr["row"][[1 ;; 5]], {2 pr["row"][[6]] Hs + Pi pr["row"][[7]], pr["row"][[6]]}], hv, tv];
     trCan = terms[Join[pr["rowCanonical"][[1 ;; 5]], {2 pr["rowCanonical"][[6]] Hs + Pi pr["rowCanonical"][[7]], pr["rowCanonical"][[6]]}], hv, tv];
     dv = dev[sgn d["Traw"], tr]; dvCan = dev[sgn d["Traw"], trCan];
     Print["     predicted row ", ts[pr["row"]], " (canonical row ", ts[pr["rowCanonical"]], ")"];
     Print["     T_num = ", N[sgn d["Traw"], 12], ";  T_pred = ", N[Total[tr], 12], ";  dev = ", e2[dv], ";  control (the canonical row) ", e2[dvCan],
      ";  (post-hoc, informative) ratio control/dev ", e2[dvCan/dv]];
     chk[key <> ": the rules predict the thimble of the non-canonical class, dev < 1e-2", dv < 10^-2];
     If[pr["row"] =!= pr["rowCanonical"],
      ctrl[key <> ": the canonical row misses the non-canonical thimble by more than 5e-2", dvCan > 5 10^-2],
      (* ZERO-CHANGE flips (added after run 2): the rules say the transported root is orthogonal to the vanishing cycle at the flipped obstacle, so the
         loop between the two paths integrates to ZERO EXACTLY (not only asymptotically): T_flip = T_canonical to integration accuracy.  Tolerance = the
         runs' panel tolerance 1e-8.  Control: the size of the loop term if the pairing were +-1 (A1 obstacle at local lift k: q^{2k} K_A1 kappa^h). *)
      Module[{fc = myDir <> "/data/hthim-" <> StringReplace[d["label"], "'" -> "p"] <> "-t" <> ToString[tv] <> "-h3.m", dc, dT, vtx, Lv, ev, kk, loopSize},
       If[FileExistsQ[fc] && hv === -1/30 + I/20,
        dc = Global`pkgGet[fc]; dT = Abs[sgn d["Traw"] - dc["T"]]/Abs[dc["T"]];
        vtx = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-geometry-table.m"]["table"][d["label"]]["vertices"][[d["flip"] + 1]];
        {Lv, ev} = {vtx[[3]], vtx[[5]]};
        kk = If[MemberQ[{39, 40, 42}, Lv], (ev - 1)/2, ev/2];
        loopSize = Abs[N[If[MemberQ[{39, 40, 42}, Lv], Exp[2 Pi I hv kk] (Exp[2 Pi I hv] - 1) (G1 /. h -> hv), Exp[2 Pi I hv kk] (Exp[2 Pi I hv] - Exp[-2 Pi I hv]) (G2 /. h -> hv)] *
             Exp[(hv/2) lamP[[Switch[Lv, 39, 1, 41, 2, 40, 3, 46, 4, 42, 5]]] . (aXi + tv dd)], 30]]/Abs[dc["T"]];
        Print["     ZERO-CHANGE flip: |T_flip - T_canonical| / |T| = ", e2[dT], " (same t, same h);  a loop with pairing +-1 at this obstacle would change T by ", e2[loopSize], " of |T|"];
        chk[key <> ": T_flip = T_canonical to the panel tolerance 1e-8 (the loop around the flipped obstacle integrates to zero)", dT < 10^-8];
        ctrl[key <> ": a pairing +-1 at the flipped obstacle would change T by more than 1e-3 of |T|", loopSize > 10^-3]]]];
     AppendTo[flipRes, <|"key" -> key, "h" -> hv, "t" -> tv, "dev" -> dv, "devCanonical" -> dvCan, "half" -> sgn|>]], {f, ff}]]];
Global`pkgPut[<|"results" -> results, "calibH1" -> calib, "flip" -> flipRes|>, myDir <> "/data/v-hcmp.m"];
section["SUMMARY"];
Print["  thimbles compared at h != h1: ", Length[results], ";  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
