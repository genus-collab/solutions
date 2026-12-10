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
(* corner-d.wls -- agent corner, item 2 CHECK: a local piece of the ACTUAL global thimbles against the corner model, at t = 20 (args: t, labels).
   For each label b: the global integrand Lambda^h <a_b, dX'/dLambda> (exact fibre: E6CPath start data, pilot sign, E6TFibre/E6TCont) is
   integrated along the corner ray Lambda = u_b s from s = 1 to s = 5 (outward labels) or down to s = 1/5 (inward labels 2, 1'), and compared with
       M_b(h) = eps_b q^{2 N_b} kappa_p^h x (the model integral over the same s-range on the canonical, resp. inward, local half),
   kappa_p^h = e^{h <kv_p, X>} = J_p/z (xi included), eps_b, N_b from conventions.md sec. 5.  The difference must be of the order of the model
   error along d, delta^{c_p} (delta = e^{-t}), c_p = 1 (E1^E2, p1, C), 2 (E4^E5), 3 (p5), 4 (p6); tolerance 100 delta^{c_p}, fixed in advance.
   Controls: kappa without xi, a wrong lift (q^{2(N+1)}), the wrong sign -eps. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/thimble/e6thimble.wl"];
Global`pkgGet[Global`pkgSP <> "/route2/s2/fix3/fix3/e6classes-fix3.wl"];
E6TInit[]; E6CInit[];
Global`pkgGet[Global`pkgSP <> "/route2/lr/corner/corner-lib.wl"];
Print["corner-d.wls   ", DateString[], "   args ", Rest[$ScriptCommandLine]];
args = Rest[$ScriptCommandLine];
tt = ToExpression[args[[1]]]; labsRun = Rest[args];
e6gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];
marks = "marks" /. e6gd; ddLR = {1, 1, 1, 2, 3, 4};
xX = -2 Pi I marks/24 + tt ddLR;                              (* x_j = <alpha_j, X>, exact, xi included *)
kv = Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/data/trop-a2.m"]["kv"];
pilotDir = Global`pkgSP <> "/route2/prod/pilot-results/data/";
tagOf = <|"2" -> "2", "2''" -> "2pp", "2'" -> "2p", "1" -> "1", "1'" -> "1p", "1''" -> "1pp", "3" -> "3"|>;
(* run 3: eps for 1' CORRECTED to +1.  trop-c (conventions.md sec. 5) has eps_1' = -1, but its single E6TCont call from Lb + 1e-10 |Lb| R
   to (3/2) Lb jumps to another fibre point (max |dx| = 3.4e7, logs/corner-d-diag.log); a stepwise continuation and the node-by-node
   continuation of this script (inward and outward, logs/corner-d-t20-inout.log, logs/corner-d-t20-1p-sign.log) both give +1.
   The other six eps_b agree with trop-c. *)
epsD = <|"2" -> 1, "2''" -> 1, "2'" -> 1, "1" -> 1, "1'" -> 1, "1''" -> 1, "3" -> 1|>;
NbD = <|"2" -> 3, "2''" -> 3, "2'" -> 3, "1" -> 0, "1'" -> 3, "1''" -> 3, "3" -> 3|>;
modelD = <|"2" -> "A1", "2''" -> "A1", "2'" -> "A1", "1''" -> "A2", "1'" -> "A2", "3" -> "C-", "1" -> "C+"|>;
cOrd = <|"2" -> 4, "2''" -> 1, "2'" -> 2, "1''" -> 1, "1'" -> 3, "3" -> 1, "1" -> 1|>;
inward = {"2", "1'"};
hTest = {-1/50 - I, -3/10 + I/5};
prec = If[tt <= 10, 100, 140];
delta = N[Exp[-tt], 30];
x3 = xX[[3]]; Q3 = Exp[-x3]; r3 = Exp[-x3/2];

(* ---- the model integrand in u (s = 1 + sg u^2), as in corner-a/-b, lambda = lamStar s ---- *)
modelF[lab_, h_, sg_] := Module[{m = modelD[lab], c, logc, f, Q, r},
   Which[
    m === "A1" && sg == 1, c = -1/4; logc = -Log[4] + I Pi;
     f[u_?NumericQ] := Module[{s = 1 + u^2, T}, T = First[SortBy[rootsA1[c s], -Im[#] &]]; Exp[h (logc + Log[s])] omA1[T] c 2 u],
    m === "A1" && sg == -1, c = -1/4; logc = -Log[4] + I Pi;
     f[u_?NumericQ] := Module[{s = 1 - u^2, T}, T = First[SortBy[rootsA1[c s], -Re[#] &]]; Exp[h (logc + Log[s])] omA1[T] c (-2 u)],
    m === "A2" && sg == 1, c = 4/27; logc = Log[4/27];
     f[u_?NumericQ] := Module[{s = 1 + u^2, p}, p = SortBy[Take[SortBy[rootsA2[c s], -Re[#] &], 2], -Im[#] &];
        Exp[h (logc + Log[s])] (dlA2[p[[1]]] - dlA2[p[[2]]]) c 2 u],
    m === "A2" && sg == -1, c = 4/27; logc = Log[4/27];
     f[u_?NumericQ] := Module[{s = 1 - u^2, rts}, rts = SortBy[Re[rootsA2[c s]], -# &];
        Exp[h (logc + Log[s])] (dlA2[rts[[1]]] - dlA2[rts[[2]]]) c (-2 u)],
    True, Module[{sgn = If[m === "C-", -1, 1]}, Q = N[Q3, 80]; r = N[r3, 80]; c = (1 + sgn r)^2; logc = 2 Log[1 + sgn r];
      f[u_?NumericQ] := Module[{s = 1 + u^2, Z}, Z = First[SortBy[rootsC[c s, Q], -Abs[#] &]]; Exp[h (logc + Log[s])] omC[Z, Q] c 2 u]]];
   f];
(* run 2: a label argument may carry a direction, "lab@out" or "lab@in" (default: in for 2 and 1', out otherwise); the global half is carried from
   the first edge E to the chosen ray along the short arc psi = Arg[R/E] (for "@out" at 2, 1' this is the long arc psi ~ 3.1 used by trop-c).
   Run 1 (logs/corner-d-t20-run1.log) used the inward panels {0,1/4,1/2,3/4,sqrt(4/5)}; the last panel lies 0.1 from the branch point u = 1
   (lambda = 0) and the 24-point Gauss rule has an error ~ 1e-33 there; run 2 refines the inward panels (method change, same tolerance). *)
labOf[s_] := First[StringSplit[s, "@"]];
dirOf[s_] := If[StringContainsQ[s, "@"], Last[StringSplit[s, "@"]], If[MemberQ[inward, labOf[s]], "in", "out"]];
panelsOf[lab_, sg_] := Which[sg == -1, {0, 1/4, 1/2, 5/8, 3/4, 4/5, 17/20, Sqrt[4/5]},
   StringStartsQ[modelD[lab], "C"], Union[Select[Sqrt[Abs[N[r3, 30]]] 2^Range[-5, 12], # < 1 &], {0, 1, 3/2, 2}],
   True, {0, 1/4, 1/2, 3/4, 1, 3/2, 2}];
nGL[lab_] := If[StringStartsQ[modelD[lab], "C"], 16, 24];

res = <||>;
pol = E6CPolish[tt, prec];
Print["  E6CPolish done", tmCn[]];
Do[Module[{lab = labOf[ls], path, spec, cd, sgnP, qCan, xb, a, Lb, E, ellb, sg, R, psi, loc, pan, gl, nodes, wts, st, ok = True, vals = {}, t0 = AbsoluteTime[],
     kapH, fM},
   path = E6CPath[lab, tt, "Prec" -> prec, "Polish" -> pol];
   If[! TrueQ[path["ok"]], Print["  ", ls, ": E6CPath failed"]; Continue[]];
   spec = path["spec"]; cd = path["cd"];
   sgnP = "sign" /. Global`pkgGet[pilotDir <> "th-" <> tagOf[lab] <> "-t" <> ToString[tt] <> ".m"];
   qCan = sgnP spec["q"]; xb = spec["xb"]; a = spec["a"]; Lb = spec["Lb"]; E = Exp[I spec["phi"]]; ellb = spec["ellb"];
   sg = If[dirOf[ls] === "in", -1, 1];
   R = sg Lb/Abs[Lb]; psi = Arg[R/E];                              (* the arc from the first edge E to the corner ray *)
   loc = E6TLocal[cd, a, xb];
   pan = panelsOf[lab, sg]; gl = E6TGL[nGL[lab], prec];
   nodes = Flatten[Table[pan[[i]] + (pan[[i + 1]] - pan[[i]]) gl[[1]], {i, Length[pan] - 1}]];
   wts = Flatten[Table[(pan[[i + 1]] - pan[[i]]) gl[[2]], {i, Length[pan] - 1}]];
   nodes = SetPrecision[nodes, prec]; wts = SetPrecision[wts, prec];
   (* first node from the local expansion on the global half, then continuation node by node *)
   Module[{u1 = nodes[[1]], r0, z0, L1},
    r0 = Abs[Lb] u1^2; L1 = Lb (1 + sg u1^2); z0 = qCan Sqrt[r0] Exp[I psi/2];
    st = E6TFibre[cd, L1, xb + z0 loc["V"] + z0^2 loc["X2"]/2, "ItMax" -> 60]];
   If[! TrueQ[st["ok"]], Print["  ", ls, ": first fibre point failed"]; Continue[]];
   Do[Module[{u = nodes[[i]], L, cont},
      L = Lb (1 + sg u^2);
      If[i > 1, cont = E6TCont[cd, st, L]; If[! TrueQ[cont["ok"]], ok = False; Print["  ", ls, ": continuation failed at node ", i, " ", cont["fail"]]; Break[]]; st = cont["st"]];
      AppendTo[vals, {u, a . st["v"], Lb 2 sg u}]], {i, Length[nodes]}];
   If[! ok, Continue[]];
   (* pointwise diagnostic: at the node nearest s = 3/2 (outward) or 3/5 (inward), the global <a, dX'/dLambda> kappa over the model's d/dlambda
      at lambda = Lambda/kappa on the chosen local half (the pointwise eps); and the global continued log against kv.x + log lambda*_can *)
   Module[{sRef = If[sg == 1, 3/2, 3/5], iN, uN, sN, LN, kap = Exp[kv[lab] . xX], lamN, dm, fg = modelF[lab, 0, sg]},
    iN = First[Ordering[Abs[(1 + sg nodes^2) - sRef], 1]]; uN = nodes[[iN]]; sN = 1 + sg uN^2; LN = Lb sN;
    dm = fg[uN]/(sg 2 uN (If[StringStartsQ[modelD[lab], "C"], (1 + If[modelD[lab] === "C-", -1, 1] r3)^2, If[modelD[lab] === "A1", -1/4, 4/27]]));
    Print["      pointwise at s = ", N[sN, 6], ": global <a,dX'/dLambda> kappa / model d/dlambda = ", s12[vals[[iN, 2]] kap/dm],
     ";  (ell_b - kv.x - log lambda*_can)/(2 pi i) = ", s12[(ellb - kv[lab] . xX - If[modelD[lab] === "A1", -Log[4] + I Pi, If[modelD[lab] === "A2", Log[4/27],
          2 Log[1 + If[modelD[lab] === "C-", -1, 1] r3]]])/(2 Pi I)], ";  Lb/(kappa lambda*) - 1 = ", sfE[Lb/(kap If[modelD[lab] === "A1", -1/4, If[modelD[lab] === "A2", 4/27,
          (1 + If[modelD[lab] === "C-", -1, 1] r3)^2]]) - 1]]];
   kapH[h_] := Exp[h kv[lab] . xX];
   Do[Module[{Gh, mh, Mh},
      Gh = Total[wts Table[Exp[h (ellb + Log[1 + sg vals[[i, 1]]^2])] vals[[i, 2]] vals[[i, 3]], {i, Length[vals]}]];
      fM = modelF[lab, h, sg];
      mh = nint[fM, pan];
      Mh = epsD[lab] qq[h]^(2 NbD[lab]) kapH[h] mh;
      res[{ls, h}] = <|"G" -> Gh, "M" -> Mh, "m" -> mh, "rel" -> relErr[Gh, Mh], "relNoXi" -> relErr[Gh, epsD[lab] qq[h]^(2 NbD[lab]) Exp[h kv[lab] . (tt ddLR)] mh],
        "relLift" -> relErr[Gh, epsD[lab] qq[h]^(2 NbD[lab] + 2) kapH[h] mh], "relSign" -> relErr[Gh, -Mh], "tol" -> 100 delta^cOrd[lab], "sg" -> sg, "psi" -> N[psi, 10]|>;
      Print["  t = ", tt, "  label ", StringPadRight[ls, 7], " (", StringPadRight[modelD[lab], 3], If[sg == 1, ", outward s in [1,5]", ", inward s in [1/5,1]"], ")  h = ",
       InputForm[h], ":  G = ", s12[Gh], "   M = ", s12[Mh], "   |G/M - 1| = ", sfE[res[{ls, h}]["rel"]], "   (100 delta^", cOrd[lab], " = ",
       sfE[res[{ls, h}]["tol"]], ";  no-xi ", sfE[res[{ls, h}]["relNoXi"]], ", lift+1 ", sfE[res[{ls, h}]["relLift"]], ", -eps ", sfE[res[{ls, h}]["relSign"]], ")"]],
     {h, hTest}];
   Print["      (", Length[nodes], " nodes, psi = ", N[psi, 6], ", ", Round[AbsoluteTime[] - t0, 0.1], " s)"]], {ls, labsRun}];

keysOK = Select[Keys[res], MemberQ[labsRun, #[[1]]] &];
chk["D: every requested label was integrated (" <> ToString[Length[Union[keysOK[[All, 1]]]]] <> " of " <> ToString[Length[labsRun]] <> ")",
  Length[Union[keysOK[[All, 1]]]] == Length[labsRun]];
Do[chk["D: " <> ls <> ": global local piece = eps_b q^{2N_b} (J_p/z) x model piece to 100 delta^{c_p} at both h",
   AllTrue[Select[keysOK, #[[1]] === ls &], res[#]["rel"] < res[#]["tol"] &]], {ls, labsRun}];
ctrl["D: kappa without xi misses by > 1e-3 at every (label, h)", AllTrue[keysOK, res[#]["relNoXi"] > 10^-3 &]];
ctrl["D: the next lift q^{2(N_b+1)} misses by > 1e-3 at every (label, h)", AllTrue[keysOK, res[#]["relLift"] > 10^-3 &]];
Global`pkgPut[<|"note" -> "agent corner, corner-d: global local pieces vs the corner models (keys {label[@dir], h}).", "t" -> tt, "res" -> res|>,
  cnDir <> "/data/corner-d-t" <> ToString[tt] <> "-" <> StringJoin[StringReplace[#, {"'" -> "p", "@" -> "_"}] & /@ labsRun] <> ".m"];
summaryExit[];
