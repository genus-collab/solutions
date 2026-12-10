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
(* asym-b.wls [T0] -- agent asym, step B: the CERTIFIED enclosures (exact rational arithmetic only).  Default t0 = 8.
   For every label b and every t >= t0 (ep = e^{-t/2} <= ep0, ep0 a certified rational upper bound of e^{-t0/2}):
   (1) a polydisc P_b(ep) in the unknowns of the wall system of corner b is mapped into itself by the wall map Phi_b (Brouwer =>
       a fixed point = a point X' of the fibre F_X lying on a reflection wall => its Lambda-value is a root of D(.; t));
   (2) at any fixed point, |rho_b - 1| <= epsBar_b(ep) with rho_b = u_b/(kappa_b lambda*_b (1 + c_b)), epsBar_b an ep-poly; hence
       |Log rho_b| <= E_b(t) := epsBar_b(ep)/(1 - epsBar_b(ep0)) <= K_b e^{-g_b t}.
   Wall systems (u = (A1, A2, B1, B2, G1) = sigma + v, w := 1/Z):
     p6   (2)   : v = -R(u, w),  w = 4 Q6/G1^2                          (G1^2 = 4 Q6 Z: double root of the g-quadratic)
     E1^E2 (2''): v = -R(u, w),  w = 4 A1 Q2/(A2^2 h(a)), a = Q1 A2/A1^2   (Z = A1^3 b_-(a)/(Q1^2 Q2): double root e2 = e3)
     p1   (1''): v = -R(u, w),  w = Q1^2 Q2/(A1^3 b_+(a))               (double root at T = 2/3)
     E4^E5 (2'), p5 (1'): the same on arm 45 with (B1, B2, Q5, Q4)
     C-+  (3, 1): v = -R(u, 1/Z), Z = r wc, pe = A2 - Q2 Z A1/pe + Q1 Q2^2 Z^2/pe^2, pf = B2 - Q4 Z B1/pf + Q5 Q4^2 Z^2/pf^2,
                 g1 = G1 - Q6 Z/g1, wc = s sqrt(pe pf g1) (s = +1 for label 3, -1 for label 1): the alpha_3 wall Z^2 = Q3 pe pf g1.
   Output: data/asym-bounds.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/asym/asym-lib.wl"];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 8];
Print["asym-b.wls   ", DateString[], "   t0 = ", t0];

asec["B0  ep0"];
ep0 = epZero[t0];
Print["  ep0 = ", ep0, " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/ep0, all terms positive)"];
achk["B0: e^{-t0/2} < ep0 (exact rational certificate)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/ep0];

Qbnd = Table[{Qv[k], 1, 2 ddA[[k]]}, {k, 6}];
sdev = Table[majPoly[sigA[[bIdx[[j]]]] - 1, Qbnd], {j, 5}];      (* |sigma_j - 1| as ep-polys, j over the base variables *)
sdev3 = majPoly[sigA[[3]] - 1, Qbnd];
Print["  |sigma - 1| leading orders (A1, A2, B1, B2, G1): ", epMin /@ sdev, "  at ep0: ", sci /@ (epAt[#, ep0] & /@ sdev)];

(* ---------------- helpers ---------------- *)
rnd[x_] := Ceiling[x 10^8]/10^8;                                  (* round a positive rational UP (keeps it an upper bound) *)
epOfRad[{K_, n_}] := <|n -> K|>;
udevOf[rad_] := Table[epAt[sdev[[j]], ep0] + rad[[j, 1]] ep0^rad[[j, 2]], {j, 5}];   (* |u_j - 1| <= udev_j, constants *)
(* majorant of R_i at a corner, with |u_j| <= 1 + udev_j and |1/Z| <= Kw ep^nw *)
Rmaj[i_, udev_, {Kw_, nw_}] := majPoly[RA[[i]] /. Zv -> 1/wv, Join[Table[{bVars[[j]], 1 + udev[[j]], 0}, {j, 5}], {{wv, Kw, nw}}, Qbnd]];
Rmaj3rest[udev_, {Kw_, nw_}] := majPoly[(RA[[3]] - Qv[3] A2 B2 G1/Zv) /. Zv -> 1/wv, Join[Table[{bVars[[j]], 1 + udev[[j]], 0}, {j, 5}], {{wv, Kw, nw}}, Qbnd]];
(* the passive-equation self-map for the arm corners: radii rad = {{K_j, n_j}}; wFun[udev] = {Kw, nw} or $Failed *)
armSelfMap[wFun_] := Module[{rad = ConstantArray[{1/100, 0}, 5], udev, wb, M, it, ok, newrad},
   Do[udev = udevOf[rad]; wb = wFun[udev];
    If[wb === $Failed, Print["  w bound failed at iteration ", it]; Return[$Failed, Module]];
    M = Table[Rmaj[bIdx[[j]], udev, wb], {j, 5}];
    newrad = Table[{rnd[2 epBound[M[[j]], epMin[M[[j]]], ep0]], epMin[M[[j]]]}, {j, 5}];
    rad = newrad, {it, 3}];
   (* final verification with the final radii *)
   udev = udevOf[rad]; wb = wFun[udev];
   M = Table[Rmaj[bIdx[[j]], udev, wb], {j, 5}];
   ok = And @@ Table[epMin[M[[j]]] >= rad[[j, 2]] && epBound[M[[j]], rad[[j, 2]], ep0] <= rad[[j, 1]], {j, 5}] && And @@ Thread[udev < 1/10];
   <|"rad" -> rad, "udev" -> udev, "w" -> wb, "M" -> M, "ok" -> ok|>];
(* H2 and h bounds from |a| <= Ka ep^na *)
hData[Ka_, na_] := Module[{a0 = Ka ep0^na, h2K, hHi, hLo},
   If[! (3 a0 < 1), Return[$Failed]];
   h2K = (9/16) Ka^2/(1 - 3 a0);                                   (* |H2| <= h2K ep^(2 na) *)
   hHi = 1 + a0/2 + (9/16) a0^2/(1 - 3 a0); hLo = 1 - a0/2 - (9/16) a0^2/(1 - 3 a0);
   <|"a0" -> a0, "H2" -> {h2K, 2 na}, "hHi" -> hHi, "hLo" -> hLo, "bpLo" -> 4/27 - (2/3) a0 - a0^2 hHi/4|>];
finalE[epN_, den_, gTarget_] := Module[{epsBar = epScale[epN, 1/den], e0, Epoly, K},
   e0 = epAt[epsBar, ep0];
   If[! (e0 < 1/2), Return[$Failed]];
   Epoly = epScale[epsBar, 1/(1 - e0)];                            (* |Log(1 + z)| <= |z|/(1 - |z|) <= epsBar(ep)/(1 - epsBar(ep0)) *)
   K = epBound[Epoly, 2 gTarget, ep0];
   <|"epsBar0" -> e0, "Epoly" -> Epoly, "g" -> gTarget, "K" -> K, "Kr" -> rnd[K]|>];
results = <||>;

(* ---------------- the arm corners ---------------- *)
armCorner[lab_, cor_, target_, reg_: True] := Module[{ck = If[reg, achk, (TrueQ[#2] &)], sm, wFun, rad, udev, wb, hd, gs, nmax = target, g, gM, N0, epN, den, R3b, Rb, lowPart, res, iA1, iA2, Qa, Qb, bA1, bA2},
   (* arm 12: (A1, A2; Q1, Q2) = base indices (1, 2); arm 45: (B1, B2; Q5, Q4) = (3, 4); p6 uses G1 = 5 *)
   {iA1, iA2, Qa, Qb} = Switch[cor, "E12" | "p1", {1, 2, Qv[1], Qv[2]}, "E45" | "p5", {3, 4, Qv[5], Qv[4]}, "p6", {5, 5, Qv[6], Qv[6]}];
   {bA1, bA2} = {bVars[[iA1]], bVars[[iA2]]};
   (* |a| <= Ka ep^na with a = Qa A2/A1^2 *)
   wFun = Switch[cor,
     "p6", Function[ud, {4/(1 - ud[[5]])^2, 8}],
     "E12" | "E45", Function[ud, Module[{na = 2 ddA[[If[cor == "E12", 1, 5]]], Ka, h, nq = 2 ddA[[If[cor == "E12", 2, 4]]]},
        Ka = (1 + ud[[iA2]])/(1 - ud[[iA1]])^2; h = hData[Ka, na];
        If[h === $Failed || h["hLo"] <= 0, $Failed, {4 (1 + ud[[iA1]])/((1 - ud[[iA2]])^2 h["hLo"]), nq}]]],
     "p1" | "p5", Function[ud, Module[{na = 2 ddA[[If[cor == "p1", 1, 5]]], Ka, h, nq},
        nq = If[cor == "p1", 2 (2 ddA[[1]]) + 2 ddA[[2]], 2 (2 ddA[[5]]) + 2 ddA[[4]]];
        Ka = (1 + ud[[iA2]])/(1 - ud[[iA1]])^2; h = hData[Ka, na];
        If[h === $Failed || h["bpLo"] <= 0, $Failed, {1/((1 - ud[[iA1]])^3 h["bpLo"]), nq}]]]];
   sm = armSelfMap[wFun];
   If[sm === $Failed, Print["  ", lab, ": self-map construction FAILED"]; Return[$Failed, Module]];
   {rad, udev, wb} = {sm["rad"], sm["udev"], sm["w"]};
   Print["  ", lab, " (", cor, "): radii of v = u - sigma (K, ep-order): ", rad, ";  |1/Z| <= ", sci[wb[[1]]], " ep^", wb[[2]]];
   ck["B " <> lab <> ": the wall map sends the polydisc |v_j| <= K_j ep^n_j (with the w-formula of the corner) into itself, for all ep <= ep0", sm["ok"]];
   hd = Switch[cor, "E12" | "p1", hData[(1 + udev[[2]])/(1 - udev[[1]])^2, 2 ddA[[1]]], "E45" | "p5", hData[(1 + udev[[4]])/(1 - udev[[3]])^2, 2 ddA[[5]]], _, None];
   If[cor =!= "p6", Print["    |a| <= ", sci[hd["a0"]], " at ep0 (< 1/3);  h in [", sci[hd["hLo"]], ", ", sci[hd["hHi"]], "];  |b_+| >= ", sci[hd["bpLo"]]]];
   (* R_3 at the wall point *)
   R3b = Rmaj[3, udev, wb];
   Print["    |R_3| <= ", sci[epBound[R3b, epMin[R3b], ep0]], " ep^", epMin[R3b]];
   (* graded symbols *)
   gs = Join[Qbnd, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 5}], {{R3s, epBound[R3b, epMin[R3b], ep0], epMin[R3b]}},
     If[hd === None, {}, {{H2s, hd["H2"][[1]], hd["H2"][[2]]}, {hs, hd["hHi"], 0}}]];
   g[e_] := gtm[e, gs, nmax]; gM[a_, b_] := gtmMul[a, b, gs, nmax];
   Module[{U1 = g[sigA[[bIdx[[iA1]]]] + vv[iA1]], U2 = g[sigA[[bIdx[[iA2]]]] + vv[iA2]], S3 = g[sigA[[3]]], c = cFirst[cor]},
    N0 = Switch[cor,
      "p6", gtmAdd[gtmPow[U1, 2, gs, nmax], gM[g[-4 Qv[6]], S3], g[4 Qv[6] R3s - (1 - 2 Qv[6])]],
      "E12" | "E45", gtmAdd[gM[gM[gtmPow[U1, 2, gs, nmax], gtmPow[U2, 2, gs, nmax]], g[1 + H2s]], gM[g[Qa/2], gtmPow[U2, 3, gs, nmax]],
        gtmNeg[gM[gtmPow[U1, 3, gs, nmax], gtmAdd[gM[g[4 Qb], S3], g[-4 Qb R3s + 1 + c]]]]],
      "p1" | "p5", gtmAdd[gM[g[(27/4) Qa^2 Qb], gM[U1, S3]], gtmPow[U1, 4, gs, nmax], gtmNeg[gM[g[(9/2) Qa], gM[U2, gtmPow[U1, 2, gs, nmax]]]],
        gM[g[(27/16) Qa^2 hs], gtmPow[U2, 2, gs, nmax]], gtmNeg[gM[g[(27/4) Qa^2 Qb R3s], U1]], gtmNeg[gM[U1, g[1 + c]]]]]];
   lowPart = N0[[1]];
   epN = gtmBound[N0, gs];
   Print["    N_b: exact part up to ep-order ", nmax, " = ", If[lowPart === 0, 0, Short[lowPart /. Qv[k_] :> Subscript[Q, k], 4]], ";  remainder min order ", epMin[N0[[2]]]];
   ck["B " <> lab <> ": all terms of N_b of ep-order < " <> ToString[target] <> " cancel exactly (the first corrections c_b are right)", epMin[epN] >= target];
   den = Switch[cor, "p6", 1 - 2 ep0^8, "E12" | "E45", (1 - udev[[iA1]])^3 (1 - epAt[majPoly[cFirst[cor], Qbnd], ep0]), "p1" | "p5", (1 - udev[[iA1]]) (1 - epAt[majPoly[cFirst[cor], Qbnd], ep0])];
   res = finalE[epN, den, target/2];
   Print["    |rho - 1| <= ", sci[epBound[epN, target, ep0]/den], " ep^", target, ";  E_b(t) <= ", sci[res["K"]], " e^{-", target/2, " t}  (t >= ", t0, ");  E_b(t0) = ", sci[epAt[res["Epoly"], ep0]]];
   ck["B " <> lab <> ": E_b(t0) < 10^-3 and the ep-poly of E_b has order >= " <> ToString[target], res =!= $Failed && epAt[res["Epoly"], ep0] < 10^-3 && epMin[res["Epoly"]] >= target];
   Join[res, <|"label" -> lab, "corner" -> cor, "rad" -> rad, "udev" -> udev, "wBound" -> wb, "R3" -> R3b, "Nlow" -> lowPart, "den" -> den, "h" -> hd|>]];

asec["B1  the five arm corners"];
Do[Module[{r = armCorner[#[[1]], #[[2]], #[[3]]]}, results[#[[1]]] = r] &[spec],
  {spec, {{"2", "p6", 10}, {"2''", "E12", 4}, {"2'", "E45", 6}, {"1''", "p1", 4}, {"1'", "p5", 10}}}];

(* ---------------- the C pair ---------------- *)
asec["B2  the C pair (labels 3 and 1)"];
cCorner[lab_, s_] := Module[{rad = ConstantArray[{1/100, 0}, 5], re = {1/100, 0}, rf = {1/100, 0}, rg = {1/100, 0}, rw = {1/100, 0}, it, udev, wb,
    M, Mpe, Mpf, Mg, Mw, ok, R3r, gs, nmax = 5, g, gM, R2g, okR2, y1 = Qv[2] + Qv[4] + Qv[6], Pm1, xK, yPoly, yK, N0, epN, den, res, e0v, oks},
   Do[
    udev = udevOf[rad];
    wb = {1/(1 - rw[[1]] ep0^rw[[2]]), -1};                         (* |1/Z| = 1/|r wc| <= ep^-1/(1 - rho_w) *)
    M = Table[Rmaj[bIdx[[j]], udev, wb], {j, 5}];
    Module[{rw0 = rw[[1]] ep0^rw[[2]], re0 = re[[1]] ep0^re[[2]], rf0 = rf[[1]] ep0^rf[[2]], rg0 = rg[[1]] ep0^rg[[2]]},
     Mpe = epAdd[sdev[[2]], epOfRad[rad[[2]]], <|3 -> (1 + udev[[1]]) (1 + rw0)/(1 - re0)|>, <|8 -> (1 + rw0)^2/(1 - re0)^2|>];
     Mpf = epAdd[sdev[[4]], epOfRad[rad[[4]]], <|5 -> (1 + udev[[3]]) (1 + rw0)/(1 - rf0)|>, <|16 -> (1 + rw0)^2/(1 - rf0)^2|>];
     Mg = epAdd[sdev[[5]], epOfRad[rad[[5]]], <|9 -> (1 + rw0)/(1 - rg0)|>]];
    Mw = epAdd[epOfRad[re], epOfRad[rf], epOfRad[rg], epMul[epOfRad[re], epOfRad[rf]], epMul[epOfRad[re], epOfRad[rg]], epMul[epOfRad[rf], epOfRad[rg]],
      epMul[epMul[epOfRad[re], epOfRad[rf]], epOfRad[rg]]];           (* |P - 1| <= (1+re)(1+rf)(1+rg) - 1 and |sqrt(P) - 1| <= |P - 1| *)
    If[it < 4,
     rad = Table[{rnd[2 epBound[M[[j]], epMin[M[[j]]], ep0]], epMin[M[[j]]]}, {j, 5}];
     re = {rnd[2 epBound[Mpe, epMin[Mpe], ep0]], epMin[Mpe]}; rf = {rnd[2 epBound[Mpf, epMin[Mpf], ep0]], epMin[Mpf]};
     rg = {rnd[2 epBound[Mg, epMin[Mg], ep0]], epMin[Mg]}; rw = {rnd[2 epBound[Mw, epMin[Mw], ep0]], epMin[Mw]}],
    {it, 4}];
   (* the last pass (it = 4) evaluated the maps on the final radii without updating them: verify the self-map inequalities *)
   oks = Join[Table[epMin[M[[j]]] >= rad[[j, 2]] && epBound[M[[j]], rad[[j, 2]], ep0] <= rad[[j, 1]], {j, 5}],
     {epMin[Mpe] >= re[[2]] && epBound[Mpe, re[[2]], ep0] <= re[[1]], epMin[Mpf] >= rf[[2]] && epBound[Mpf, rf[[2]], ep0] <= rf[[1]],
      epMin[Mg] >= rg[[2]] && epBound[Mg, rg[[2]], ep0] <= rg[[1]], epMin[Mw] >= rw[[2]] && epBound[Mw, rw[[2]], ep0] <= rw[[1]]},
     {rw[[1]] ep0^rw[[2]] < 1/10, re[[1]] ep0^re[[2]] < 1/10, rf[[1]] ep0^rf[[2]] < 1/10, rg[[1]] ep0^rg[[2]] < 1/10}, Thread[udev < 1/10]];
   Print["  ", lab, " (s = ", s, "): radii v ", rad, "; |pe-1| <= ", re, ", |pf-1| <= ", rf, ", |g1-1| <= ", rg, ", |wc - s| <= ", rw, "  ({K, ep-order})"];
   achk["B " <> lab <> ": the C wall map (v, pe, pf, g1, wc) sends its polydisc into itself for all ep <= ep0 (and |P - 1| < 1: principal sqrt, pe, pf, g1, wc != 0)", And @@ oks];
   (* bounds for the final numerator *)
   R3r = Rmaj3rest[udev, wb];
   Pm1 = Mw; xK = {epBound[Pm1, epMin[Pm1], ep0], epMin[Pm1]};                                     (* |x| = |P - 1| *)
   yPoly = epAdd[epMul[epMul[epAdd[<|0 -> 1|>, sdev[[2]], epOfRad[rad[[2]]]], epAdd[<|0 -> 1|>, sdev[[4]], epOfRad[rad[[4]]]]], epAdd[<|0 -> 1|>, sdev[[5]], epOfRad[rad[[5]]]]], <|0 -> -1|>];
   yPoly = DeleteCases[yPoly, 0];
   yK = {epBound[yPoly, epMin[yPoly], ep0], epMin[yPoly]};                                          (* |y| = |A2 B2 G1 - 1| *)
   e0v = xK[[1]] ep0^xK[[2]];
   Print["    |x| = |pe pf g1 - 1| <= ", sci[xK[[1]]], " ep^", xK[[2]], ";  |y| = |A2 B2 G1 - 1| <= ", sci[yK[[1]]], " ep^", yK[[2]], ";  |R_3 - Q3 A2 B2 G1/Z| <= ",
    sci[epBound[R3r, epMin[R3r], ep0]], " ep^", epMin[R3r]];
   gs = Join[Qbnd, {{rr, 1, 1}}, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 5}],
     {{T1s, (1/8) xK[[1]]^2/(1 - e0v), 2 xK[[2]]}, {T2s, (3/8) xK[[1]]^2/(1 - e0v), 2 xK[[2]]}, {xs, xK[[1]], xK[[2]]}, {ys, yK[[1]], yK[[2]]},
      {R3rs, epBound[R3r, epMin[R3r], ep0], epMin[R3r]}}];
   g[e_] := gtm[e /. Qv[3] -> rr^2, gs, nmax]; gM[a_, b_] := gtmMul[a, b, gs, nmax];     (* at C: Q3 = r^2 exactly (r = e^{-x_3/2}) *)
   (* SHARPENING: v2 = A2 - sigma_2 = -R_2(u, 1/Z) EXACTLY, with 1/Z = 1/(r wc) = s (1 + x)^(-1/2)/r = s (1 - x/2 + T2)/r and Q3 = r^2;
      every term of R_2 has Q3^m3 Z^-k with 2 m3 - k >= 1, so r^(2 m3 - k) is a non-negative power (checked).  This makes the exact
      order-4 part (-Q2 Q3 from sigma_3, -2 Q2 Q3 from -2 Q3 y1, +Q2 Q3 from -s r v2 + ...) cancel, and the bound is O(ep^5). *)
   Module[{cr = CoefficientRules[Expand[RA[[2]] /. Zv -> 1/wv], Join[bVars, {wv}, QA]], U, IZ},
    okR2 = AllTrue[cr, 2 #[[1, 9]] - #[[1, 6]] >= 1 &];
    U = Table[g[sigA[[bIdx[[j]]]] + vv[j]], {j, 5}]; IZ = g[s (1 - xs/2 + T2s)];
    R2g = Fold[gtmAdd, {0, <||>}, Map[Function[term, Module[{ex = term[[1]], mono},
        mono = term[[2]] (Times @@ (QA^ReplacePart[ex[[7 ;; 12]], 3 -> 0])) rr^(2 ex[[9]] - ex[[6]]);
        gtmMulL[Join[{g[mono]}, Flatten[Table[ConstantArray[U[[j]], ex[[j]]], {j, 5}], 1], ConstantArray[IZ, ex[[6]]]], gs, nmax]]], cr]]];
   achk["B " <> lab <> ": every term of R_2 has Q3^m3 Z^-k with 2 m3 - k >= 1 (so R_2(u, 1/(r wc)) is a polynomial in r)", okR2];
   Module[{A2g = gtmAdd[g[sigA[[2]]], gtmNeg[R2g]], B2g = g[sigA[[4]] + vv[4]], G1g = g[sigA[[6]] + vv[5]], P0m, inner},
    P0m = gtmAdd[gM[gM[A2g, B2g], G1g], g[-1 - y1]];                                               (* A2 B2 G1 - 1 - y1, exact low part *)
    inner = gtmAdd[g[T1s + (1 + ys) T2s - xs ys/2], P0m];
    N0 = gtmAdd[g[sigA[[3]] - 1 - Qv[3]], gtmScal[gM[g[rr], inner], -s], g[-R3rs - 2 Qv[3] y1 + s rr Qv[3] y1]]];
   epN = gtmBound[N0, gs];
   Print["    Num: exact part up to ep-order ", nmax, " = ", Short[N0[[1]] /. Qv[k_] :> Subscript[Q, k], 4], ";  remainder min order ", epMin[N0[[2]]]];
   achk["B " <> lab <> ": all terms of the C numerator of ep-order < 5 cancel exactly (c_b = -+ r (Q2 + Q4 + Q6) is right, and the order-4 terms cancel too)", epMin[epN] >= 5];
   den = (1 - ep0)^2 (1 - ep0 (ep0^2 + ep0^4 + ep0^8));                                             (* |(1 - s r)^2 (1 - s r y1)| from below *)
   res = finalE[epN, den, 5/2];
   Print["    |rho - 1| <= ", sci[epBound[epN, 5, ep0]/den], " ep^5;  E_b(t) <= ", sci[res["K"]], " e^{-5 t/2}  (t >= ", t0, ");  E_b(t0) = ", sci[epAt[res["Epoly"], ep0]]];
   achk["B " <> lab <> ": E_b(t0) < 10^-3 and the ep-poly of E_b has order >= 5", res =!= $Failed && epAt[res["Epoly"], ep0] < 10^-3 && epMin[res["Epoly"]] >= 5];
   Join[res, <|"label" -> lab, "corner" -> If[s == 1, "C-", "C+"], "rad" -> rad, "rhoE" -> re, "rhoF" -> rf, "rhoG" -> rg, "rhoW" -> rw, "udev" -> udev, "x" -> xK, "y" -> yK,
     "R3rest" -> R3r, "Nlow" -> N0[[1]], "den" -> den|>]];
results["3"] = cCorner["3", 1];
results["1"] = cCorner["1", -1];

(* ---------------- the lemma's global consequences ---------------- *)
asec["B3  disjointness, lifts, and the complete list of roots"];
(* Re ell^[1]_b(t) = level_b t + log|lambda*_b| + Re Log(1 + c_b);  |log|lambda*|| <= 2 for the arm corners (log 4 < 2, log(27/4) < 2:
   e^2 > 7 > 27/4 > 4 by the partial sum 1 + 2 + 2 + 4/3 + 2/3 = 7), and |2 log|1 -+ r|| <= 2 ep/(1 - ep) at C; |Re Log(1 + c)| <= cbar/(1 - cbar). *)
Module[{lev = <|"2" -> 42, "2''" -> 39, "2'" -> 40, "1" -> 38, "1'" -> 46, "1''" -> 41, "3" -> 38|>, off, Emax, gaps, cbar, okLevels, sepC},
  achk["B3: e^2 > 7 (partial sum 1 + 2 + 2 + 4/3 + 2/3), so log 4 < 2 and log(27/4) < 2", 1 + 2 + 2 + 4/3 + 2/3 == 7 && 7 > 27/4 > 4];
  cbar = Max[Table[epAt[majPoly[cFirst[cornerOf[b]] /. rr -> rr, Append[Qbnd, {rr, 1, 1}]], ep0], {b, labelsA}]];
  off = 2 + 2 ep0/(1 - ep0) + cbar/(1 - cbar);                              (* |Re ell^[1]_b - level_b t| <= off *)
  Emax = Max[Table[epAt[results[b]["Epoly"], ep0], {b, labelsA}]];
  (* different levels: |Re ell_b - Re ell_b'| >= t - 2 off - 2 Emax >= t0 - 2 off - 2 Emax > 0 *)
  achk["B3: labels on different levels are separated in Re ell for all t >= t0: t0 - 2 (2 + 2 ep0/(1-ep0) + cbar/(1-cbar)) - 2 max E_b(t0) > 0",
   t0 - 2 off - 2 Emax > 0];
  (* the C pair, same level: Re(ell_1 - ell_3) = 4 Re artanh(r) + Re(Log(1 + c_1) - Log(1 + c_3)), r = ep e^{i pi/8}:
     4 Re artanh r >= 4 ep cos(pi/8) - 4 ep^3/(1 - ep^2);  cos(pi/8) > 23/25 since (4 (23/25)^2 - 2)^2 < 2 and 4 (23/25)^2 > 2 [cos^2(pi/8) = (2 + sqrt 2)/4];
     |Log(1 + c)| <= cbarC/(1 - cbarC), cbarC <= ep (ep^2 + ep^4 + ep^8).  Need (divided by ep, all subtracted terms increasing in ep): *)
  achk["B3: cos(pi/8) > 23/25 (exact: 4 (23/25)^2 - 2 > 0 and (4 (23/25)^2 - 2)^2 < 2)", 4 (23/25)^2 - 2 > 0 && (4 (23/25)^2 - 2)^2 < 2];
  sepC = 4 (23/25) - 4 ep0^2/(1 - ep0^2) - 2 (ep0^2 + ep0^4 + ep0^8)/(1 - ep0 (ep0^2 + ep0^4 + ep0^8)) - ep0^3 (results["1"]["Epoly"] // epBound[#, 4, ep0] &) - ep0^3 (results["3"]["Epoly"] // epBound[#, 4, ep0] &);
  achk["B3: the C pair is separated for all t >= t0: Re(ell^[1]_1 - ell^[1]_3) - E_1 - E_3 >= ep (4 cos(pi/8) - O(ep^2)) > 0 (checked at ep0, the bracket decreases in ep)", sepC > 0];
  Print["  separation margins: levels t0 - 2 off - 2 Emax = ", N[t0 - 2 off - 2 Emax, 6], ";  C pair (Re(ell_1 - ell_3) - E_1 - E_3)/ep >= ", N[sepC, 6]];
  achk["B3: max_b E_b(t) <= max_b E_b(t0) < pi for t >= t0 (so the lift integer of each label is constant on [t0, infinity))", Emax < 3]];

asec["B4  the enclosure table"];
Print["  label  corner  g_b   K_b (E_b(t) <= K_b e^{-g_b t}, t >= ", t0, ")   E_b(10)       E_b(15)       E_b(20)"];
Do[Module[{r = results[b]},
   Print["  ", StringPadRight[b, 5], "  ", StringPadRight[r["corner"], 5], "  ", r["g"], "     ", sci[r["Kr"]], "        ",
    sci[epAt[r["Epoly"], Exp[-5]]], "   ", sci[epAt[r["Epoly"], Exp[-15/2]]], "   ", sci[epAt[r["Epoly"], Exp[-10]]]]], {b, labelsA}];
achk["B4: every label has a certified enclosure", AllTrue[labelsA, AssociationQ[results[#]] && NumericQ[results[#]["K"]] &]];

(* ---------------- control: a wrong first correction must break the exact cancellation ---------------- *)
asec["B5  controls"];
Module[{cSave = cFirst, r},
  cFirst["E12"] = -Qv[1]/2 - Qv[2];                         (* wrong coefficient of Q2 *)
  r = Quiet[armCorner["2''-wrong-c", "E12", 4, False]];   (* checks inside are not registered *)
  actrl["B5: E1^E2 with c = -Q1/2 - Q2 (wrong): the order-2 terms do NOT cancel (the cancellation check is not vacuous)", r === $Failed || ! (epMin[r["Epoly"]] >= 4)];
  cFirst = cSave];

Global`pkgPut[<|"note" -> "agent asym, asym-b: certified enclosures |ell_b(t) - ell^[1]_b(t) - 2 pi i N_b| <= E_b(t) for t >= t0. ep = e^{-t/2}. " <>
    "Epoly = <|n -> K_n|> means E_b(t) <= sum_n K_n e^{-n t/2}; K = K_b with E_b(t) <= K_b e^{-g_b t} (the simple form; Kr = K rounded up). " <>
    "ell^[1]_b(t) = <kv_b, X(t)> + log lambda*_b + Log(1 + c_b(t)), <kv_b, X(t)> = level t + i phase, log(-1/4) = -log 4 + i pi, log(4/27) real, log (1 -+ r)^2 = 2 Log(1 -+ r); " <>
    "Q_k = e^{i pi marks_k/12} e^{-dd_k t}, r = e^{i pi/8} e^{-t/2}, marks = (1,2,3,2,1,2), dd = (1,1,1,2,3,4).",
   "t0" -> t0, "ep0" -> ep0, "labels" -> labelsA,
   "corner" -> cornerOf, "kv" -> kvA, "level" -> Map[# . {1, 1, 1, 2, 3, 4} &, kvA], "phase" -> Map[-2 Pi (# . marks)/24 &, kvA],
   "lambdaStar" -> lamStar, "logLambdaStar" -> <|"C-" -> 2 Log[1 - rr], "C+" -> 2 Log[1 + rr], "E12" -> -Log[4] + I Pi, "E45" -> -Log[4] + I Pi, "p6" -> -Log[4] + I Pi,
     "p1" -> Log[4/27], "p5" -> Log[4/27]|>,
   "c" -> cFirst, "QalongD" -> Table[Qv[k] -> Exp[I Pi marks[[k]]/12] Exp[-ddA[[k]] tt], {k, 6}], "rAlongD" -> (rr -> Exp[I Pi/8] Exp[-tt/2]),
   "liftN" -> liftN,
   "bounds" -> Association[Table[b -> KeyTake[results[b], {"g", "K", "Kr", "Epoly", "epsBar0", "rad", "Nlow"}], {b, labelsA}]]|>,
  asymDir <> "/data/asym-bounds-t" <> ToString[t0] <> ".m"];
Print["  written data/asym-bounds-t", t0, ".m"];
aSummaryExit[];
