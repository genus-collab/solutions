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
(* vf7-branch.wls -- agent verify, link F7: the branch of log Lambda through the whole chain, re-derived with my own code.
   S1  certified start (t = 1/1000): Im ell_b in the half-strip of sigma_b (exact, rational pi bounds) => ell_b = Log u_b (principal);
       the start vertex ell_b + 2 pi i nStart - i pi k0 = Log((-1)^k0 u_b) (Part B's ray-k0 branch), so kStart = sigma + 2 nStart = k0.
   S2  Part B's branch (code-line match in e6lg-rays.wls) and the detour radius (cos(6/20) > 0: no extra lift on the arc).
   S3  the link at t1 = 5, RE-DERIVED independently of asym-match.wl and vt-arith.wl: my own interval evaluation of item 4's
       ell^[1]_b(5) = level t + i phase + log lambda* + Log(1 + c_b(5)) from the bounds file's exact data, item 4's certified E_b(5),
       and the tracker's certified balls (end of F15, start of F16): 'others' and 'lift' tests, and N_b recomputed.
   S4  item 4's frame on the line: level = kv.dd, phase = -2 pi kv.marks/24, Q_k = e^{-x_k}, r^2 = Q_3; E_b decreasing, E_b(5) < pi.
   S5  item 3's geometry table (target-c): every start and vertex q-exponent = 2(n + N_j) + a_p with the certified N and nb, and its
       bend lists = the certified canonical lists (ids and sides).
   Controls must be detected. *)
t00 = AbsoluteTime[];
SP = Global`pkgSP <> "/";
FO = SP <> "route2/vtrack/final-out/"; TV = SP <> "route2/vtrack/final/trule/tracker-v3/"; OUT = SP <> "route2/links/verify/";
npass = 0; nfail = 0; nctl = 0; nctlDet = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, detected_, info_: ""] := (nctl++; If[TrueQ[detected], nctlDet++; Print["CONTROL detected:     ", name, "  ", info], nfail++; Print["FAIL CONTROL NOT detected: ", name, "  ", info]]);
tm[] := ToString[Round[AbsoluteTime[] - t00, 0.1]] <> " s";
ts[x_] := ToString[x, InputForm];
sha[f_] := FileHash[f, "SHA256", All, "HexString"];
piLo = 3141592653589793238462643383279/10^30; piHi = piLo + 1/10^30;
chk["S0 rational pi bounds", N[Pi - piLo, 60] > 0 && N[piHi - Pi, 60] > 0];
Global`pkgGet[TV <> "e6-def.wl"]; labels = VTDefLabels; specs = VTDefStrings;
st = Global`pkgGet[FO <> "results/start.m"];
sigma = st["sigma"]; nS = specs[[All, "nStart"]]; k0s = specs[[All, "k0"]];

(* ---------------- S1 ---------------- *)
halfOK[b_, bl_] := Module[{lo = Im[bl[[1]]] - bl[[2]], hi = Im[bl[[1]]] + bl[[2]]},
   Switch[sigma[[b]], 1, lo > piHi/2 && hi < piLo, -1, lo > -piLo && hi < -piHi/2, 0, lo > -piLo/2 && hi < piLo/2]];
chk["S1 certified sigma = (1, -1, -1, 0, 0, 0, 0); at t = 1/1000 every Im ell_b lies strictly inside its half-strip ((pi/2, pi), (-pi, -pi/2), (-pi/2, pi/2)): ell_b = Log u_b (principal)",
  sigma === {1, -1, -1, 0, 0, 0, 0} && AllTrue[Range[7], halfOK[#, st["endBalls"][[#]]] &], ts[N[Im[st["endBalls"][[All, 1]]], 12]]];
chk["S1 the first job starts from the same balls' branch (E01 start balls in the same half-strips)", AllTrue[Range[7], halfOK[#, Global`pkgGet[FO <> "results/E01_0.001-0.15/result.m"]["startBalls"][[#]]] &]];
chk["S1 level identity: k0 - sigma - 2 nStart = 0 for all 7 labels (nStart = (0,1,1,0,0,0,0) of e6-def.wl), i.e. kStart = k0", k0s - sigma - 2 nS === ConstantArray[0, 7], ts[{k0s, nS}]];
startOK[b_, bl_] := Module[{lo = Im[bl[[1]]] - bl[[2]] + 2 nS[[b]] piLo - k0s[[b]] piHi, hi = Im[bl[[1]]] + bl[[2]] + 2 nS[[b]] piHi - k0s[[b]] piLo}, lo > -piLo/2 && hi < piLo/2];
chk["S1 the start vertex ell_b + 2 pi i nStart has Im - pi k0 in (-pi/2, pi/2): it IS Log((-1)^k0 u_b) + i pi k0, the start of the ray-k0 thimble of Part B's branch",
  AllTrue[Range[7], startOK[#, st["endBalls"][[#]]] &]];
Module[{s2 = sigma}, s2[[2]] = 1; ctl["S1-c sigma(2'') = +1 breaks the half-strip test", ! AllTrue[Range[7], Function[b, Block[{sigma = s2}, halfOK[b, st["endBalls"][[b]]]]]]]];
Module[{bl = st["endBalls"]}, bl[[3, 1]] += 2 piLo I; ctl["S1-c label 2' on the next lift (+2 pi i) fails the principal-branch test", ! halfOK[3, bl[[3]]]]];
Module[{n2 = nS}, n2[[1]] = 1; ctl["S1-c nStart(2) = 1 breaks the level identity and the start-vertex test", (k0s - sigma - 2 n2 =!= ConstantArray[0, 7]) && ! Block[{nS = n2}, startOK[1, st["endBalls"][[1]]]]]];

(* ---------------- S2: Part B's branch, code-line match ---------------- *)
rays = Global`pkgImport[SP <> "e6i/e6lg-rays.wls", "Text"];
chk["S2 Part B (e6lg-rays.wls): integrand Exp[I Pi h k] Exp[h (lg0 + Log[(-1)^k L/(2 Cosh[6 uu])])], lg0 = log(2 cosh 6u) continued, detour delta = 1/20, the extra 2 pi i only if Cos[6 dl] < 0",
  StringContainsQ[rays, "N[Exp[I Pi h k] Exp[h (lg0[uu, side, dl] + Log[(-1)^k L/(2 Cosh[6 uu])])], wp + 10]"] && StringContainsQ[rays, "delta = 1/20"] &&
   StringContainsQ[rays, "lg0[u_, side_, dl_] := If[Re[u] <= 0, -6 u + Log[1 + Exp[12 u]], 6 u + Log[1 + Exp[-12 u]] - side 2 Pi I Boole[Cos[6 dl] < 0]]"]];
chk["S2 6 delta = 3/10 < pi/2 (exact): on the detour Re cosh 6u > 0, the principal log of (-1)^k Lambda is continuous, no lift is added", 3/10 < piLo/2];
chk["S2 Part B's curve uses the 27 = W.omega_1 (pc = prod over G1 = orbs[[1]] of (e^{<c, X>} - mu)) with x = -2 pi i marks/24 + M^-1 tau",
  StringContainsQ[rays, "G1 = orbs[[1]]"] && StringContainsQ[rays, "CoefficientList[Expand[Times @@ (a - mu)], mu]"] && StringContainsQ[rays, "a = expW[#, tau] & /@ G1"] &&
   StringContainsQ[rays, "expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec]"]];

(* ---------------- S3: the link at t1 = 5, independent ---------------- *)
bd = Global`pkgGet[TV <> "link/data/asym-bounds-t5.m"];
chk["S3 bounds file = item 4's asym-bounds-t5.m (sha256 e2788011), t0 = 5, labels = VTDefLabels, liftN = (3, 2, 2, 0, 3, 3, 3)",
  StringTake[sha[TV <> "link/data/asym-bounds-t5.m"], 8] === "e2788011" && bd["t0"] === 5 && bd["labels"] === labels && (bd["liftN"] /@ labels) === {3, 2, 2, 0, 3, 3, 3}];
rlo[x_] := Rationalize[N[x, 100], 0] - 10^-85; rhi[x_] := Rationalize[N[x, 100], 0] + 10^-85;
ri[x_] := If[MatchQ[x, _Integer | _Rational], Interval[{x, x}], Interval[{rlo[x], rhi[x]}]];
cmul[{a_, b_}, {c_, d_}] := {a c - b d, a d + b c}; cadd[{a_, b_}, {c_, d_}] := {a + c, b + d};
cexpi[th_] := {ri[Cos[th]], ri[Sin[th]]};
logI[x_Interval] := (If[! (Min[x] > 0), Print["logI domain"]; Abort[]]; Interval[{rlo[Log[Min[x]]], rhi[Log[Max[x]]]}]);
atanI[x_Interval] := Interval[{rlo[ArcTan[Min[x]]], rhi[ArcTan[Max[x]]]}];
clog1p[{a_, b_}] := Module[{wr = 1 + a, wi = b}, If[! (Min[wr] > 0), Print["clog1p domain"]; Abort[]]; {logI[wr^2 + wi^2]/2, atanI[wi/wr]}];   (* Log(1 + z), Re(1 + z) > 0 *)
marks = {1, 2, 3, 2, 1, 2}; dd = {1, 1, 1, 2, 3, 4};
ell1[b_, t_] := Module[{cor = bd["corner"][b], Qs, rr5, sub, cb, ll, lv, ph},
   Qs = Table[cmul[cexpi[2 Pi marks[[k]]/24], {ri[Exp[-dd[[k]] t]], Interval[{0, 0}]}], {k, 6}];
   rr5 = cmul[cexpi[Pi/8], {ri[Exp[-t/2]], Interval[{0, 0}]}];
   cb = Fold[cadd, {Interval[{0, 0}], Interval[{0, 0}]}, Map[Function[term, Module[{pw = {Interval[{1, 1}], Interval[{0, 0}]}},
        Do[Do[pw = cmul[pw, If[v <= 6, Qs[[v]], rr5]], {term[[1, v]]}], {v, 7}]; cmul[{ri[Re[term[[2]]]], ri[Im[term[[2]]]]}, pw]]],
       CoefficientRules[Expand[bd["c"][cor]], Join[Array[Global`Qv, 6], {Global`rr}]]]];
   ll = Switch[cor, "C-", 2 # & /@ clog1p[{-rr5[[1]], -rr5[[2]]}], "C+", 2 # & /@ clog1p[rr5], "E12" | "E45" | "p6", {ri[-Log[4]], ri[Pi]}, "p1" | "p5", {ri[Log[4/27]], Interval[{0, 0}]}];
   lv = bd["level"][cor]; ph = bd["phase"][cor];
   cadd[cadd[{Interval[{lv t, lv t}], ri[ph]}, ll], clog1p[cb]]];
eUp[b_, t_] := Module[{ep = rhi[Exp[-t/2]]}, Total[KeyValueMap[#2 ep^#1 &, bd["bounds"][b]["Epoly"]]]];
chk["S3 item 4's log lambda* forms are the ones evaluated here (exact symbolic comparison with logLambdaStar)",
  bd["logLambdaStar"]["C-"] === 2 Log[1 - Global`rr] && bd["logLambdaStar"]["C+"] === 2 Log[1 + Global`rr] && Simplify[bd["logLambdaStar"]["p6"] - (I Pi - Log[4])] === 0 &&
   Simplify[bd["logLambdaStar"]["p1"] - Log[4/27]] === 0 && Simplify[bd["logLambdaStar"]["E12"] - (I Pi - Log[4])] === 0];
chk["S3 every K_n of every Epoly is >= 0 (E_b(t) decreasing in t)", AllTrue[labels, AllTrue[Values[bd["bounds"][#]["Epoly"]], # >= 0 &] &]];
E5 = eUp[#, 5] & /@ labels; L5 = ell1[#, 5] & /@ labels;
Print["  E_b(5) upper bounds: ", N[E5, 3], "  (", tm[], ")"];
chk["S3 E_b(5) < pi for every label, so for t >= 5 the lift of each label is constant", AllTrue[E5, # < piLo &]];
F15 = Global`pkgGet[FO <> "results/F15_4.75-5/result.m"]; F16 = Global`pkgGet[FO <> "results/F16_5-5.25/result.m"];
chk["S3 the tracker balls used: F15 ends at 5 and F16 starts at 5 (CERTIFIED)", F15["T2"] === 5 && F16["T1"] === 5 && F15["status"] === "CERTIFIED" && F16["status"] === "CERTIFIED"];
linkTest[balls_, NN_, LL_, EE_] := Table[Module[{c = balls[[i, 1]], r = balls[[i, 2]], others, D, lift, nMine},
    others = AllTrue[Complement[Range[7], {i}], Function[j, Re[c] - r > Max[LL[[j, 1]]] + EE[[j]] || Re[c] + r < Min[LL[[j, 1]]] - EE[[j]]]];
    D = Im[c] - LL[[i, 2]] - 2 NN[[i]] Interval[{piLo, piHi}];
    lift = Max[Abs[D]] + r + EE[[i]] < piLo;
    nMine = Round[N[(Im[c] - Min[LL[[i, 2]]])/(2 Pi)]];
    {labels[[i]], others, lift, nMine}], {i, 7}];
Nvec = bd["liftN"] /@ labels;
lkE = linkTest[F15["endBalls"], Nvec, L5, E5]; lkS = linkTest[F16["startBalls"], Nvec, L5, E5];
Print["  link (end balls of F15): ", lkE]; Print["  link (start balls of F16): ", lkS];
chk["S3 INDEPENDENT link at t1 = 5 (end balls of F15 and start balls of F16): 'others' (the tracker's label-b root is not in any other label's disc, by Re) and 'lift' (|Im difference to ell1_b + 2 pi i N_b| + radii + E_b < pi) for all 7 labels",
  AllTrue[Join[lkE, lkS], #[[2]] && #[[3]] &]];
chk["S3 N_b recomputed from the certified balls = (3, 2, 2, 0, 3, 3, 3) = item 4's liftN", lkE[[All, 4]] === Nvec && lkS[[All, 4]] === Nvec, ts[lkE[[All, 4]]]];
ctl["S3-c liftN of label 2 changed by +1", ! AllTrue[linkTest[F15["endBalls"], Nvec + UnitVector[7, 1], L5, E5], #[[3]] &]];
ctl["S3-c liftN of label 1 changed by -1", ! AllTrue[linkTest[F15["endBalls"], Nvec - UnitVector[7, 4], L5, E5], #[[3]] &]];
Module[{bs = F15["endBalls"]}, bs[[{1, 4}]] = bs[[{4, 1}]]; ctl["S3-c tracker labels 2 and 1 swapped", ! AllTrue[linkTest[bs, Nvec, L5, E5], #[[2]] && #[[3]] &]]];
Module[{bs = F15["endBalls"]}, bs[[{4, 7}]] = bs[[{7, 4}]]; ctl["S3-c tracker labels 1 and 3 (both level 38, corners C+ and C-) swapped", ! AllTrue[linkTest[bs, Nvec, L5, E5], #[[2]] && #[[3]] &]]];
Print["  (", tm[], ")"];

(* ---------------- S4: item 4's frame on the line ---------------- *)
chk["S4 level = kv.dd and phase = -2 pi kv.marks/24 for all 7 corners (exact)", AllTrue[Keys[bd["kv"]], bd["level"][#] === bd["kv"][#] . dd && bd["phase"][#] === -2 Pi (bd["kv"][#] . marks)/24 &]];
chk["S4 Q_k along d = e^{2 pi i marks_k/24 - dd_k t} = e^{-x_k(t)} with x(t) = -2 pi i marks/24 + t dd; r = e^{i pi/8 - t/2}, r^2 = Q_3",
  AllTrue[Range[6], Simplify[(Global`Qv[#] /. bd["QalongD"]) - Exp[2 Pi I marks[[#]]/24 - dd[[#]] Global`tt]] === 0 &] &&
   Simplify[(Global`rr /. bd["rAlongD"])^2 - (Global`Qv[3] /. bd["QalongD"])] === 0];
chk["S4 corners: 2 -> p6, 2'' -> E12, 2' -> E45, 1 -> C+, 1' -> p5, 1'' -> p1, 3 -> C-; levels 42, 39, 40, 38, 46, 41, 38",
  (bd["corner"] /@ labels) === {"p6", "E12", "E45", "C+", "p5", "p1", "C-"} && (bd["level"][bd["corner"][#]] & /@ labels) === {42, 39, 40, 38, 46, 41, 38}];

(* ---------------- S5: item 3's geometry table in the certified labelling ---------------- *)
gt = Global`pkgGet[SP <> "route2/lr/target/data/e6lr-geometry-table.m"]; tab = gt["table"];
aOf[L_] := If[MemberQ[{39, 40, 42}, L], 1, 0];               (* A1 corners carry log(-1/4) = -log 4 + i pi: one factor q *)
nb = (k0s - sigma)/2;
idOf[s_] := ToExpression[StringSplit[s, ":"]];
expoOK[NN_, nbv_] := AllTrue[Range[7], Function[b, Module[{vs = tab[labels[[b]]]["vertices"]},
      AllTrue[vs, Function[v, Module[{jn = idOf[v[[1]]]}, v[[5]] === 2 (jn[[2]] + NN[[jn[[1]]]]) + aOf[v[[3]]]]]] &&
       idOf[vs[[1, 1]]] === {b, nbv[[b]]} && tab[labels[[b]]]["startExpo"] === 2 (NN[[b]] + nbv[[b]]) + aOf[vs[[1, 3]]]]]];
chk["S5 item 3's geometry table: every start is j_o:nb (nb = (k0 - sigma)/2 = nStart) and every vertex and start q-exponent = 2(n + N_j) + a_p with the CERTIFIED N",
  nb === nS && expoOK[Nvec, nb]];
chk["S5 item 3's strings (vertices after the start, with sides) = the certified canonical lists VTDefStrings, all 7 labels",
  AllTrue[Range[7], Function[b, Map[{idOf[#[[1]]], #[[6]]} &, Rest[tab[labels[[b]]]["vertices"]]] === specs[[b, "canon"]]]]];
Do[ctl["S5-c N of label " <> labels[[j]] <> " + 1 contradicts item 3's exponents", ! expoOK[Nvec + UnitVector[7, j], nb]], {j, 7}];
ctl["S5-c start lift of 2'' taken as 0 (principal at the start of ray 1) contradicts item 3's start", ! expoOK[Nvec, ReplacePart[nb, 2 -> 0]]];

Global`pkgPut[<|"linkEnd" -> lkE, "linkStart" -> lkS, "E5" -> E5, "ell1at5" -> Map[N[{Min[#], Max[#]}, 20] &, L5, {2}], "nb" -> nb|>, OUT <> "data/vf7-branch.m"];
Print[""]; Print["SUMMARY vf7-branch: ", npass, " PASS, ", nfail, " FAIL; controls detected ", nctlDet, " of ", nctl, "  (", tm[], ")"];
