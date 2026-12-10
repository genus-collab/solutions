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
(* f7-check.wls -- link F7 of the E6 genus-0 CRC proof (agent F7, 1 Oct 2026): the branch conventions of log Lambda are the same along the
   whole chain, so that every power of q = Q = e^{i pi h} in A^{-1} = R(Q) M(h) is right.

   THE CHAIN (each hand-over is a section below; every claim is an EXACT computation -- integers, rationals, symbolic identities in q, h, z --
   or a code/data reading quoted in the log; floating-point numbers appear only in checks labelled "numerical sanity").
     (a) Part B (e6lg-rays.wls): on ray k, Lambda^h := e^{i pi h k} ((-1)^k Lambda)^h, principal power of (-1)^k Lambda = 2 cosh 6u > 0.
     (b) stage 1 (agents op / even / thimble): log Lambda = log|Lambda| + i pi k on the ray-k path; Pi_k(0) = sum_beta m_beta T_beta(0);
         at small t the level-k thimble of label b starts at Log((-1)^k u_b) + i pi k.
     (c) classes (e6classes-fix3.wl): ell_j = Log u_j (principal) at t0 = 1/1000, continued; nb_j defined by
         ell_j(t0) + 2 pi i nb_j = i pi k0 + Log((-1)^k0 u_j(t0)); canonical T_b starts at ell_b + 2 pi i nb, far end Im = pi k0;
         level-k thimble = the canonical one translated by i pi (k - k0) in ell, = Q^(k-k0) T_b; R(Q) has the entries +-Q^(k - k0).
     (d) certificate: start regime R = 1/500 certifies ell_b = log 2 + i pi sigma_b + F_b = Log u_b on (0, 1/1000] (sigma = sign Im u_b constant);
         one continuous branch on (0, 6]; link at t1 = 5: ell_b = ell1_b + 2 pi i N_b + theta_b, |theta_b| < pi, N = (3,2,2,0,3,3,3).
     (e) items 1-3 (trop / target / global): Lambda^h = kappa_p^h e^{h ell_p}, ell_p = ell - kv_p.x, kappa_p^h = e^{h kv_p.x} = J_p/z;
         obstacle lifts N_j, start lifts N_j + nb, start value eps q^{2N} K (eps = +1 for all seven labels after the 1' correction).
   OUTPUT: data/f7-results.m; the log ends with the counts.  Controls: every hand-over is re-run with ONE label's branch shifted by one lift
   (2 pi i) on one side only; each such shift must be detected (an exact identity fails, or a wrong power of q appears in R or in A^{-1}). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  [" <> ToString[info] <> "]"]]; ok];
ctrl[l_, detected_, info_: ""] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l, If[info === "", "", "  [" <> ToString[info] <> "]"]]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
F7 = Global`pkgSP <> "/route2/links/F7/";
in = F7 <> "in/";
Print["f7-check.wls  ", DateString[], "  ", $Version];
sha[f_] := FileHash[f, "SHA256", All, "HexString"];

(* item 3's corner rules (agent global), loaded first: they define Cart, obsN, deriveRow, ... *)
Global`pkgGet[in <> "global-lib.wl"];
obsNlib = obsN;

gd = Global`pkgGet[in <> "e6-group-data-tracker.m"]; CartG = "Cart" /. gd; marks = "marks" /. gd;
dd = {1, 1, 1, 2, 3, 4};
trk = {"2", "2''", "2'", "1", "1'", "1''", "3"};                       (* tracker / classes / obstacle order j = 1..7 *)
rL = {"1", "1'", "1''", "3", "2", "2'", "2''"};                          (* R's column order = M's row order *)
k0Of = <|"2" -> 1, "2''" -> 1, "2'" -> 1, "1" -> 0, "1'" -> 0, "1''" -> 0, "3" -> 0|>;
piLo = 3141592653589793/10^15; piHi = 3141592653589794/10^15;          (* 3.141592653589793 < pi < 3.141592653589794 *)
chk["rational bounds of pi used throughout: 3141592653589793/10^15 < pi < 3141592653589794/10^15", piLo < Pi < piHi];
Print["  input hashes: start.m ", sha[in <> "cert-start.m"], ";  e6-def.wl ", sha[in <> "e6-def.wl"], ";  bounds ", sha[in <> "asym-bounds-t5.m"]];

(* =========================================================================================================================== *)
section["A  Part B (a) <-> stage 1 (b): the branch of Lambda^h on ray k"];
(* A1: on ray k (mu = e^{i pi k/6} e^u, tau = 0), (-1)^k Lambda_B = 2 cosh 6u, so the principal power of (-1)^k Lambda is |Lambda|^h and
   Part B's Lambda^h = e^{i pi h k} |Lambda|^h = e^{h (log|Lambda| + i pi k)}: stage 1's log Lambda = log|Lambda| + i pi k. *)
chk["A1  (-1)^k (mu^6 + mu^-6) = 2 cosh 6u for mu = e^{i pi k/6} e^u, k = 0..11 (symbolic identity)",
  AllTrue[Range[0, 11], Simplify[TrigToExp[(-1)^# (Exp[6 (uu + I Pi #/6)] + Exp[-6 (uu + I Pi #/6)]) - 2 Cosh[6 uu]]] === 0 &]];
Module[{src = Global`pkgImport[in <> "e6lg-rays.wls", "Text"]},
  chk["A1' Part B's code integrates Exp[I Pi h k] Exp[h (lg0 + Log[(-1)^k L/(2 Cosh[6 uu])])], lg0 = log(2 cosh 6u) (code reading, e6lg-rays.wls)",
   StringContainsQ[src, "N[Exp[I Pi h k] Exp[h (lg0[uu, side, dl] + Log[(-1)^k L/(2 Cosh[6 uu])])], wp + 10]"] &&
    StringContainsQ[src, "lg0[u_, side_, dl_] := If[Re[u] <= 0, -6 u + Log[1 + Exp[12 u]], 6 u + Log[1 + Exp[-12 u]] - side 2 Pi I Boole[Cos[6 dl] < 0]]"] &&
    StringContainsQ[src, "delta = 1/20"]]];
(* A2: the even-ray detour |u| = 1/20: |Im 6u| <= 3/10 < pi/2, so Re cosh 6u > 0 on the arc and the principal log of 2 cosh 6u is continuous there;
   lg0 adds no 2 pi i (Cos[6/20] > 0): the detoured rays carry the same branch. *)
chk["A2  detour radius 1/20: 6/20 < pi/2 (rational bound) and Cos[6/20] > 0, so no 2 pi i is added on the arc",
  6/20 < piLo/2 && Cos[6/20] > 0];
op = Global`pkgGet[in <> "route2-op.m"]; vv = op["v"];
opRows = Table[Module[{r = op["rays"][[k + 1]], P},
    P = r["PhiStarPos"];
    <|"k" -> k, "pair" -> ((# . CartG . vv) & /@ P), "pairRec" -> r["pairingsV"], "m" -> r["m"], "mRec" -> ((-r["omegaMinus"] . CartG . #) & /@ P),
      "labels" -> r["labels"], "L0" -> r["Lambda0"], "branch" -> r["logLambdaBranch"]|>], {k, 0, 11}];
chk["A3  route2-op.m: <beta, v> recomputed (beta.Cart.v) = recorded pairings, m_beta recomputed (-<omega_-, beta>) = recorded m, on all 12 rays",
  AllTrue[opRows, #["pair"] === #["pairRec"] && #["m"] === #["mRec"] &]];
chk["A3' route2-op.m records the branch 'Im log Lambda = pi k on the path from (-1)^k 2 to (-1)^k infinity (t = 0)' on all 12 rays, Lambda0 = (-1)^k 2",
  AllTrue[opRows, StringContainsQ[#["branch"], "Im log Lambda = pi k"] && #["L0"] == (-1)^#["k"] 2 &]];
(* A4: Pi_k(0) (Part B) = e^{i pi h k} G(-h,0)/6;  T_beta(0) = <beta, v> e^{i pi h k} G(-h,0)/12 (stage 1, same branch). *)
G0[h_] := Gamma[-h/2]^2/(2 Gamma[-h]);
partB[k_, h_] := Exp[I Pi h k] G0[h]/6;
stage1[k_, h_, sh_: 0] := Sum[opRows[[k + 1, "m", i]] opRows[[k + 1, "pair", i]] Exp[I Pi h (k + 2 sh)] G0[h]/12, {i, Length[opRows[[k + 1, "m"]]]}];
chk["A4  Pi_k(0) = sum_beta m_beta T_beta(0) exactly for k = 0..11 (symbolic in h; sum m_beta <beta,v> = 2 on every ray), both sides carrying e^{i pi h k}",
  AllTrue[Range[0, 11], Simplify[partB[#, hS] - stage1[#, hS]] === 0 &], "sum m<beta,v> = " <> ts[Table[opRows[[k + 1, "m"]] . opRows[[k + 1, "pair"]], {k, 0, 11}]]];
(* A5: the 1-jets (rows of B) use the same branch: d/dtau e^{h (log|Lambda| + i pi k)} = h e^{i pi (h-1) k} |Lambda|^{h-1} dLambda/dtau *)
chk["A5  1-jets: d/dtau e^{h(log rho + i pi k)} = h e^{i pi (h-1) k} rho^{h-1} d((-1)^k rho)/dtau for k = 0..11 (Part B's factor e^{i pi (h-1) k})",
  AllTrue[Range[0, 11], Simplify[D[Exp[hS (Log[rho[tau]] + I Pi #)], tau] - hS Exp[I Pi (hS - 1) #] rho[tau]^(hS - 1) D[(-1)^# rho[tau], tau], rho[tau] > 0] === 0 &]];
Do[ctrl["A-ctl ray " <> ToString[k] <> ": Part B's branch shifted by one lift (e^{i pi h (k+2)}) no longer equals the stage-1 decomposition (ratio q^2)",
   ! (Simplify[partB[k, hS] - stage1[k, hS, 1]] === 0) && Simplify[stage1[k, hS, 1]/partB[k, hS] - Exp[2 I Pi hS]] === 0 && Exp[2 I Pi/7] != 1], {k, {0, 3, 5}}];

(* =========================================================================================================================== *)
section["B  stage 1 (b) <-> classes (c): the levels k0, the start lifts nb and the powers of Q in R"];
tg = Global`pkgGet[in <> "e6lr-target.m"];
Rtask = {{0, 1, 1, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 1, 0}, {0, 0, -QQ^2, QQ^2, 0, 0, 0}, {0, 0, 0, 0, QQ^2, 0, 0}, {QQ^4, 0, QQ^4, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, QQ^4}, {-QQ^6, 0, 0, QQ^6, 0, 0, 0}} /. QQ -> q;
chk["B1  R of the task (rows rays 0..6, columns 1, 1', 1'', 3, 2, 2', 2'') = e6lr-target.m's R = the classes' R; det R = 2 Q^18",
  Rtask === tg["R"] && tg["labels"] === rL && Expand[Det[Rtask]] === 2 q^18];
Rexp = Table[If[Rtask[[k + 1, b]] === 0, None, Exponent[Rtask[[k + 1, b]], q]], {k, 0, 6}, {b, 7}];
chk["B2  every nonzero entry of R is +-Q^(k - k0(b)) (k = ray, k0 = 1 for 2, 2', 2'', 0 for 1, 1', 1'', 3)",
  And @@ Flatten[Table[If[Rtask[[k + 1, b]] === 0, True, MemberQ[{q^(k - k0Of[rL[[b]]]), -q^(k - k0Of[rL[[b]]])}, Rtask[[k + 1, b]]]], {k, 0, 6}, {b, 7}]],
  "exponents " <> ts[Rexp]];
chk["B2' every nonzero R_{k,b}: label b belongs to ray k's cluster (route2-op.m labels of ray k; Lambda0 = (-1)^k 2)",
  And @@ Flatten[Table[If[Rtask[[k + 1, b]] === 0, True, MemberQ[opRows[[k + 1, "labels"]], rL[[b]]]], {k, 0, 6}, {b, 7}]]];
Module[{src = Global`pkgImport[in <> "e6classes-fix3.wl", "Text"]},
  chk["B3  classes code (e6classes-fix3.wl): ell_j(t0) = Log u_j(t0) principal, continued; nb_j = the lift with ell_j + 2 pi i nb_j = i pi k0 + Log((-1)^k0 u_j(t0)); level-k start nb + (k-k0)/2 (code reading)",
   StringContainsQ[src, "ellC = FoldList[#1 + Log[#2[[2]]/#2[[1]]] &, Log[L[[1]]], Transpose[{Most[L], Rest[L]}]];"] &&
    StringContainsQ[src, "nb = Table[With[{k0 = If[j <= 3, 1, 0]}, Round[(Im[I Pi k0 + Log[(-1)^k0 L0[[j]]]] - Im[Log[L0[[j]]]])/(2 Pi)]], {j, 7}];"] &&
    StringContainsQ[src, "\"nStart\" -> inf[\"nb\"] + (k - inf[\"k0\"])/2"]]];
chk["B4  lemma: Log u - Log(-u) = i pi sign(Im u) for Im u != 0 (FullSimplify under Im u > 0 and Im u < 0)",
  FullSimplify[Log[uS] - Log[-uS], Im[uS] > 0] === I Pi && FullSimplify[Log[uS] - Log[-uS], Im[uS] < 0] === -I Pi];
st = Global`pkgGet[in <> "cert-start.m"]; sig = st["sigma"];
Global`pkgGet[in <> "e6-def.wl"];
nbDef = #["nStart"] & /@ VTDefStrings; k0Def = #["k0"] & /@ VTDefStrings;
nbClasses = {0, 1, 1, 0, 0, 0, 0};          (* classes-result.json: nb = 1 for 2'' and 2', nb = 0 otherwise *)
chk["B5  tracker strings (e6-def.wl): labels, k0 = (1,1,1,0,0,0,0) and nStart = (0,1,1,0,0,0,0) = the classes' k0 and nb",
  (#["label"] & /@ VTDefStrings) === trk && k0Def === (k0Of /@ trk) && nbDef === nbClasses];
(* by B4 the classes' nb_b equals (k0 - sigma_b)/2 with sigma_b = sign Im u_b(t0) (2-cluster) and 0 (1-cluster, k0 = 0, sigma = 0) *)
chk["B6  CERTIFIED level identity k0 - sigma_b - 2 nb_b = 0 for all seven labels (sigma from start.m = " <> ts[sig] <> ")",
  k0Def - sig - 2 nbDef === ConstantArray[0, 7]];
tk = Global`pkgGet[in <> "track5.m"];
L0n = tk["crits"][[All, "Lc"]];
nbNum = Table[With[{k0 = If[j <= 3, 1, 0]}, Round[(Im[I Pi k0 + Log[(-1)^k0 L0n[[j]]]] - Im[Log[L0n[[j]]]])/(2 Pi)]], {j, 7}];
chk["B7  numerical sanity (track5.m, the classes' input at t0): t0 = first step = 1/1000; sign Im u_j(t0) = sigma for 2, 2'', 2'; the classes' nb formula on these values gives (0,1,1,0,0,0,0)",
  tk["t0"] === 1/1000 && tk["steps"][[1, 1]] === 1/1000 && Sign[Im[L0n[[1 ;; 3]]]] === sig[[1 ;; 3]] && nbNum === nbClasses];
Do[ctrl["B-ctl " <> trk[[j]] <> ": its branch shifted by one lift (sigma -> sigma + 2, i.e. ell -> ell + 2 pi i at t -> 0+) breaks the level identity",
   (k0Def - (sig + 2 UnitVector[7, j]) - 2 nbDef)[[j]] =!= 0], {j, 7}];
ctrl["B-ctl 2'': nb = 0 instead of 1 (the canonical start one lift low) breaks the level identity", (k0Def - sig - 2 (nbDef - UnitVector[7, 2]))[[2]] =!= 0];

(* =========================================================================================================================== *)
section["C  classes (c) <-> certified start (d): principal branch at t0 = 1/1000"];
sth = Global`pkgGet[in <> "cert-start-theory.m"]; as = Global`pkgGet[in <> "cert-assembly.m"];
chk["C1  start.m: R = 1/500, decided (0, R/2] = (0, 1/1000], ok, 50 checks / 0 failed",
  st["R"] === 1/500 && st["tEnd"] === 1/1000 && st["tEnd"] === st["R"]/2 && st["ok"] === True && st["checks"] === {50, 0}];
chk["C1' start-theory.m: ok, labels identified (part B), 25 / 0, bound to this start.m (sha256)",
  sth["ok"] === True && sth["labelsOK"] === True && sth["checks"] === {25, 0} && sth["startSha"] === sha[in <> "cert-start.m"]];
chk["C1'' assembly.m: certified, range (0, 6], first piece {0, 1/1000, start}, next piece starts at 1/1000, theory bound to the same start.m",
  as["certified"] === True && as["range"] === {0, 6} && as["pieces"][[1]] === {0, 1/1000, "start"} && as["pieces"][[2, 1]] === 1/1000 &&
   as["theory"]["startSha"] === sha[in <> "cert-start.m"] && as["checks"] === {204, 0} && as["controls"] === {13, 13}];
Module[{src = Global`pkgImport[in <> "vtrack-start.wls", "Text"], lg = Global`pkgImport[in <> "cert-start.log", "Text"]},
  chk["C2  the certified start formula ell_b = log|L0| + i pi sigma_b + F_b, F_b = Log(1 + R s V_b/L0), sigma_b = certified sign of Im V_b (code reading, vtrack-start.wls)",
   StringContainsQ[src, "ellTM[[b]] = tmAddBall[FTM[[b]], bAdd[bLogR[Abs[L0]], bScale[bPi[], I sig[[b]]]]]"] &&
    StringContainsQ[src, "sig[[b]] = If[L0 > 0, 0, Module[{rg = VTCRange[VTCImTM[Vtm], 0, 1/2]}, Which[rg[[1]] > 0, 1, rg[[2]] < 0, -1, True, 0]]];"]];
  chk["C2' the start log certifies the sign of Im V for 2, 2'', 2' on [0, R/2] and the level condition for all 7 strings (7 + 3 PASS lines, no FAIL)",
   Length[StringCases[lg, "PASS  sign of Im V for"]] == 3 && Length[StringCases[lg, "the far end is level with the start's lift (k0 - sigma - 2 nStart = 0)"]] == 7 &&
    ! StringContainsQ[lg, "FAIL"]]];
eb = st["endBalls"];
imLoHi[b_] := {Im[b[[1]]] - b[[2]], Im[b[[1]]] + b[[2]]};
princTest[j_, ball_] := Module[{lo, hi}, {lo, hi} = imLoHi[ball];
   Switch[sig[[j]], 1, piHi/2 < lo && hi < piLo, -1, -piLo < lo && hi < -piHi/2, 0, -piLo/2 < lo && hi < piLo/2]];
imTab = Table[{trk[[j]], sig[[j]], N[imLoHi[eb[[j]]], 12]}, {j, 7}];
chk["C3  EXACT: the certified ell_b(1/1000) balls have Im in (pi/2, pi) for sigma = +1 (2), in (-pi, -pi/2) for sigma = -1 (2'', 2'), in (-pi/2, pi/2) for sigma = 0: Im ell_b in (-pi, pi), the PRINCIPAL Log u_b(1/1000)",
  AllTrue[Range[7], princTest[#, eb[[#]]] &], ts[imTab]];
stripTest[j_, ball_, nb_] := Module[{lo, hi, m = 2 nb - k0Def[[j]]}, {lo, hi} = imLoHi[ball];
   If[m >= 0, {lo, hi} = {lo + m piLo, hi + m piHi}, {lo, hi} = {lo + m piHi, hi + m piLo}];
   -piLo/2 < lo && hi < piLo/2];
chk["C4  EXACT: Im(ell_b(1/1000) + 2 pi i nb) - pi k0 in (-pi/2, pi/2) for all seven labels: the canonical start lies on the level-k0 strip (Part B's ray k0)",
  AllTrue[Range[7], stripTest[#, eb[[#]], nbDef[[#]]] &]];
Module[{dev = Table[Abs[Log[L0n[[j]]] - eb[[j, 1]]], {j, 7}], near},
  near = Table[First[Ordering[Table[Abs[Log[L0n[[j]]] - eb[[i, 1]]], {i, 7}], 1]], {j, 7}];
  chk["C5  numerical sanity: the classes' principal logs Log u_j(t0) (track5.m, about 18 digits) lie within 1e-12 of the certified centres, each nearest its own label",
   Max[dev] < 10^-12 && near === Range[7], "max dev " <> ToString[ScientificForm[N[Max[dev]], 3]]]];
chk["C6  the labels are the same objects on both sides: track5's wall roots and m (the classes' critical points) = the tracker's VTDefWalls (start-theory part B identifies the certified roots by these walls)",
  tk["crits"][[All, "a"]] === VTDefWalls[[All, 1]] && tk["crits"][[All, "m"]] === VTDefWalls[[All, 2]]];
Do[Module[{shifted = {eb[[j, 1]] + s 2 I piLo, eb[[j, 2]]}},
   ctrl["C-ctl " <> trk[[j]] <> ": its certified ball shifted by " <> If[s > 0, "+", "-"] <> "2 pi i (one lift) fails the principal-branch test", ! princTest[j, shifted]]],
  {j, 7}, {s, {1, -1}}];

(* =========================================================================================================================== *)
section["D  certificate link (d) <-> items 1-4 (e): N, kappa_p, the J-basis and the corner convention"];
bd = Global`pkgGet[in <> "asym-bounds-t5.m"]; tmod = Global`pkgGet[in <> "trop-models.m"]; corn = tmod["corners"];
lk = as["link"]; liftN = bd["liftN"]; Nvec = liftN /@ trk;
chk["D1  assembly link: t1 = 5, the end balls and the start balls ACCEPTED (own, others, lift) for all seven labels",
  lk["t1"] === 5 && lk["end"]["ok"] === True && lk["start"]["ok"] === True &&
   AllTrue[Join[lk["end"]["labels"], lk["start"]["labels"]], #["own"] && #["others"] && #["lift"] &]];
Module[{alog = Global`pkgImport[in <> "cert-assembly.log", "Text"]},
  chk["D1' assembly log: bounds file sha256 e2788011... (= my copy), liftN = (3, 2, 2, 0, 3, 3, 3), last line CERTIFIED: (0, 6]",
   StringContainsQ[alog, "PASS  (g) bounds file is item 4's asym-bounds-t5.m (sha256 e2788011...)  " <> sha[in <> "asym-bounds-t5.m"]] &&
    StringContainsQ[alog, "liftN = (3, 2, 2, 0, 3, 3, 3)"] && StringContainsQ[alog, "CERTIFIED: (0, 6]"]]];
chk["D2  bounds labels = tracker labels; liftN = (3, 2, 2, 0, 3, 3, 3) = the task's N = obsN of item 3 (global-lib.wl) = trop's obstacle lifts N_j",
  bd["labels"] === trk && Nvec === {3, 2, 2, 0, 3, 3, 3} && obsNlib === Nvec];
cornerOf = bd["corner"];
chk["D3  item 4's corner of each label = trop's corner (kv equal): 2 p6, 2'' E1^E2, 2' E4^E5, 1 C+, 1' p5, 1'' p1, 3 C-",
  cornerOf === <|"2" -> "p6", "2''" -> "E12", "2'" -> "E45", "1" -> "C+", "1'" -> "p5", "1''" -> "p1", "3" -> "C-"|> &&
   AllTrue[trk, bd["kv"][cornerOf[#]] === corn[#]["kv"] &]];
chk["D3' item 1's global root a_b and m of each label (trop dictionary) = the tracker's VTDefWalls: the same seven labels",
  Table[{corn[l]["dictionary"]["a"], corn[l]["dictionary"]["m"]}, {l, trk}] === VTDefWalls];
chk["D4  EXACT: level(p) = kv_p.dd and phase(p) = Im <kv_p, xi> = -2 pi (kv_p.marks)/24 for all seven corners (so level t + i phase = kv_p.x(t), the log of kappa_p)",
  AllTrue[Keys[bd["kv"]], bd["level"][#] === bd["kv"][#] . dd && (bd["phase"][#] - (-2 Pi (bd["kv"][#] . marks)/24)) === 0 &],
  ts[bd["phase"]]];
logStarTrop = <|"E12" -> -Log[4] + I Pi, "E45" -> -Log[4] + I Pi, "p6" -> -Log[4] + I Pi, "p1" -> Log[4/27], "p5" -> Log[4/27],
   "C-" -> 2 Log[1 - rr], "C+" -> 2 Log[1 + rr]|>;                    (* conventions.md section 1, column log lambda*_can *)
chk["D5  item 4's log lambda* = trop's log lambda*_can (A1: -log 4 + i pi, Im = pi; A2: log(4/27); C-+: 2 Log(1 -+ r)), and exp of it = lambda* (= trop's lambdaStar)",
  AllTrue[Keys[logStarTrop], Simplify[bd["logLambdaStar"][#] - logStarTrop[#]] === 0 && Simplify[Exp[bd["logLambdaStar"][#]] - bd["lambdaStar"][#]] === 0 &] &&
   AllTrue[trk, Simplify[(corn[#]["lambdaStar"] /. Symbol["r3"] -> Symbol["rr"]) - bd["lambdaStar"][cornerOf[#]]] === 0 &]];
chk["D5' the canonical local logs are PRINCIPAL: log lambda*_can = Log lambda* exactly at the A1 corners (Im = pi) and the A2 corners (Im = 0) -- item 2's K_A1, K_A2 use lift 0 = this value",
  AllTrue[{"E12", "E45", "p6", "p1", "p5"}, (bd["logLambdaStar"][#] - Log[bd["lambdaStar"][#]]) === 0 &] &&
   Im[bd["logLambdaStar"]["p6"]] === Pi && Im[bd["logLambdaStar"]["p1"]] === 0];
fx = Global`pkgGet[in <> "e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
ptCorner = {"E12", "p1", "E45", "p5", "p6"};                            (* Part K's P1..P5 *)
aXi = -2 Pi I marks/24;
chk["D6  EXACT: Part K's J-basis exponents (e6lg-fix.m) lambda_p = 2 kv_p for P1..P5 and lambda_C = 2 kv_C; (h/2) <lambda_p, xi> = i h phase(p): kappa_p^h = e^{h kv_p.x} = J_p/z as entire functions of X (no branch choice)",
  Table[lamP[[i]] === 2 bd["kv"][ptCorner[[i]]], {i, 5}] === ConstantArray[True, 5] && lamC === 2 bd["kv"]["C-"] &&
   AllTrue[Range[5], Simplify[(1/2) lamP[[#]] . aXi - I bd["phase"][ptCorner[[#]]]] === 0 &]];
dictN = Association[Table[l -> corn[l]["dictionary"]["N"], {l, trk}]];
chk["D7  EXACT: trop's start lifts N_b (conventions.md section 5) = N_j + nb = (3,2,2,0,3,3,3) + (0,1,1,0,0,0,0) = (3,3,3,0,3,3,3)",
  (dictN /@ trk) === Nvec + nbDef];
gt = Global`pkgGet[in <> "e6lr-geometry-table.m"]; tab = gt["table"];
aOfLevel[L_] := If[MemberQ[{39, 40, 42}, L], 1, 0];
geomOK[NN_] := And @@ Flatten[Table[Module[{jn = ToExpression[StringSplit[v[[1]], ":"]]}, v[[5]] === 2 (jn[[2]] + NN[[jn[[1]]]]) + aOfLevel[v[[3]]]], {l, trk}, {v, tab[l]["vertices"]}]] &&
   AllTrue[trk, tab[#]["startExpo"] === 2 (NN[[First[Flatten[Position[trk, #]]]]] + nbDef[[First[Flatten[Position[trk, #]]]]]) + aOfLevel[tab[#]["vertices"][[1, 3]]] &];
chk["D8  EXACT: every vertex j:n of the seven strings (target-c, t = 10, 15, 20) has q-exponent e = 2(n + N_j) + a (a = 1 at A1 levels 39, 40, 42; 0 at A2 and C), and every start e = 2(N_j + nb) + a, with the CERTIFIED N_j: the geometry table is in the certificate's labelling",
  geomOK[Nvec], ts[Table[l -> tab[l]["startExpo"], {l, trk}]]];
(* item 3 re-derived with the certified N and the corrected signs (eps = +1 for all seven) *)
dictCert = Association[Table[l -> <|"eps" -> 1, "N" -> dictN[l]|>, {l, trk}]];
derC = Association[Table[l -> deriveRow[l, tab, dictCert], {l, rL}]];
Cder = Table[derC[l]["row"], {l, rL}];
gc = Global`pkgGet[in <> "global-Cderived.m"];
chk["D9  item 3 re-derived (global-lib.wl deriveRow) with obsN = the certified N, start lifts N_j + nb and eps = +1: all seven strings parse (every start and vertex lift consistent) and C = item 3's C_derived = C_target (49 entries)",
  AllTrue[rL, AssociationQ[derC[#]] &] && Simplify[Cder - gc["Cderived"]] === ConstantArray[0, {7, 7}] && Simplify[Cder - tg["Ctarget"]] === ConstantArray[0, {7, 7}]];
Module[{dTrop = deriveRow["1'", tab, Association[Table[l -> <|"eps" -> If[l === "1'", -1, 1], "N" -> dictN[l]|>, {l, trk}]]]},
  chk["D10 the 1' correction is a sign, not a branch: with trop's eps(1') = -1 the 1' row is exactly -C (no power of q changes)",
   AssociationQ[dTrop] && Simplify[dTrop["row"] + Cder[[2]]] === ConstantArray[0, 7]]];
Do[Module[{res, refused, Cs, outcome},
   obsN = ReplacePart[obsNlib, j -> obsNlib[[j]] + 1];
   res = Table[deriveRow[l, tab, Association[Table[ll -> <|"eps" -> 1, "N" -> dictN[ll] + If[ll === trk[[j]], 1, 0]|>, {ll, trk}]]], {l, rL}];
   obsN = obsNlib;
   refused = Select[res, ! AssociationQ[#] &];
   outcome = If[refused =!= {}, "item 3 refuses: " <> ts[First[refused]],
     Cs = Table[r["row"], {r, res}]; "item 3 accepts the strings but C changes in rows " <> ts[Select[Range[7], Simplify[Cs[[#]] - Cder[[#]]] =!= ConstantArray[0, 7] &] /. i_Integer :> rL[[i]]]];
   ctrl["D-ctl " <> trk[[j]] <> ": its link lift N_j + 1 (one extra lift) contradicts the exponents of the geometry table (D8 fails)", ! geomOK[Nvec + UnitVector[7, j]], outcome]], {j, 7}];
obsN = obsNlib;
Do[Module[{res = deriveRow[trk[[j]], tab, Association[Table[ll -> <|"eps" -> 1, "N" -> dictN[ll] + If[ll === trk[[j]], 1, 0]|>, {ll, trk}]]]},
   ctrl["D-ctl' " <> trk[[j]] <> ": its start lift N_b + 1 alone is refused (start lift != n + N_j)", ! AssociationQ[res], ts[res]]], {j, 7}];

(* =========================================================================================================================== *)
section["E  end to end: A^{-1} = R(Q) M(h) against Part K's closed form, and the q-power bookkeeping of single rays"];
ap = Global`pkgGet[in <> "e6lg-apred2.m"]; Ainv = "B" /. ("AinvClosed" /. ap); AinvA = "A" /. ("AinvClosed" /. ap);
gfac = tg["colFactors"];
Mof[C_] := Table[Join[Table[C[[b, p]] gfac[[p]], {p, 5}], {(2 C[[b, 6]] HarmonicNumber[-1 - hh] + Pi C[[b, 7]])/zz, C[[b, 6]]}], {b, 7}];
Mder = Mof[Cder];
chk["E1  M(C) built from item 3's C (M_bp = C g_p/z, z M_b,1C = 2 C_W H_{-1-h} + pi C_R, M_b,omega = C_W) = e6lr-target.m's M", Simplify[Mder - tg["M"]] === ConstantArray[0, {7, 7}]];
eqB[RR_, MM_] := Simplify[RR . MM - Ainv] === ConstantArray[0, {7, 7}];
badRows[RR_, MM_] := Select[Range[0, 6], Simplify[(RR . MM - Ainv)[[# + 1]]] =!= ConstantArray[0, 7] &];
chk["E2  EXACT (symbolic in q, h, z): R(Q) . M(C_derived) = A^{-1}_pred(B) of Part K (e6lg-apred2.m), all 49 entries", eqB[Rtask, Mder]];
chk["E2' non-vacuity: R . M differs from labelling A's closed form (rows " <> ts[Select[Range[0, 6], Simplify[(Rtask . Mder - AinvA)[[# + 1]]] =!= ConstantArray[0, 7] &]] <> ")",
  Simplify[Rtask . Mder - AinvA] =!= ConstantArray[0, {7, 7}]];
(* ray 3 end to end *)
Module[{lg = derC["2"]["log"], st2, p6pieces, sumP6, row3},
  st2 = First[Select[lg, #[[1]] === "start" &]];
  p6pieces = Select[lg, #[[1]] =!= "start" && #[[2]] === 42 &];
  sumP6 = Expand[q^(2 st2[[3]]) (1 + q^2) + Total[p6pieces[[All, 6]]]];
  Print["  ray 3 = Q^2 T[2] (R row 3).  T[2]'s p6 column (level 42) from item 3's pieces:"];
  Print["     start at p6, inward, local lift N = ", st2[[3]], " = N_2 + nb = ", Nvec[[1]], " + ", nbDef[[1]], ":  eps q^{2N} (1 + q^2) = ", ts[Expand[q^(2 st2[[3]]) (1 + q^2)]]];
  Do[Print["     ", pc[[1]], " ", pc[[4]], " in gap ", pc[[3]], ": ", ts[pc[[6]]]], {pc, p6pieces}];
  row3 = Expand[q^2 Cder[[5]]];
  Print["     sum = ", ts[sumP6], ";  times R_{3,2} = Q^(3-1) = Q^2:  ", ts[Expand[q^2 sumP6]], ";  Part K: ", ts[("B" /. ("LP" /. ap))[[5, 4]]]];
  Print["     the absolute local lift of ray 3's start at p6: (k - k0)/2 + nb + N_2 = 1 + 0 + 3 = 4  ->  q^8 = Q^2 q^6"];
  chk["E3  ray 3 end to end: R_{3,2} = Q^2, T[2]'s p6 coefficient = q^6 (1 + q^2) + (level-42 passages) = q^2 + q^8, product q^4 + q^10 = Part K's A^{-1}(ray 3, p6); the whole row 3 = Q^2 C[T2] = Part K's row 3 (LP, LW, LR)",
   sumP6 === Expand[q^2 + q^8] && Expand[q^2 sumP6] === Expand[("B" /. ("LP" /. ap))[[5, 4]]] &&
    row3[[1 ;; 5]] === Expand[Table[("B" /. ("LP" /. ap))[[p, 4]], {p, 5}]] && row3[[6]] === Expand[("B" /. ("LW" /. ap))[[4]]] && row3[[7]] === Expand[("B" /. ("LR" /. ap))[[4]]]]];
Module[{s1 = First[Select[derC["2'"]["log"], #[[1]] === "start" &]], s5 = First[Select[derC["2''"]["log"], #[[1]] === "start" &]]},
  Print["  ray 1 = T[2'] (Q^0; level 1 = k0): start lift N = ", s1[[3]], " = N_2' + nb = 2 + 1;  ray 5 = Q^4 T[2'']: start lift ", s5[[3]], " = 2 + 1, absolute (5-1)/2 + 1 + 2 = 5 -> q^10 = Q^4 q^6"];
  chk["E4  rays 1 and 5: their thimbles' start lifts are N_j + nb = 3 (nb = 1 from the certified sigma = -1), and Q^(k - k0) = 1, Q^4", s1[[3]] === 3 && s5[[3]] === 3 && Rtask[[2, 6]] === 1 && Rtask[[6, 7]] === q^4]];
(* controls: one label's branch shifted by one lift on ONE side of the R . M hand-over *)
Do[Module[{Ms, Rs, br},
   Ms = Mder; Ms[[b]] = q^(2 s) Ms[[b]];                               (* the M side sees T_b one lift higher/lower *)
   br = badRows[Rtask, Ms];
   ctrl["E-ctl M-side " <> rL[[b]] <> " " <> If[s > 0, "+1", "-1"] <> " lift: R . M != A^{-1}_pred(B); wrong power q^" <> ToString[2 s] <> " in rows " <> ts[br],
    br =!= {} && br === Select[Range[0, 6], Rtask[[# + 1, b]] =!= 0 &]];
   Rs = Rtask; Rs[[All, b]] = q^(2 s) Rs[[All, b]];                    (* the R side sees T_b one lift higher/lower *)
   ctrl["E-ctl R-side " <> rL[[b]] <> " " <> If[s > 0, "+1", "-1"] <> " lift: wrong power of Q in R's column, R . M != A^{-1}_pred(B)", ! eqB[Rs, Mder]];
   Rs = Rtask; Rs[[All, b]] = q^(-2 s) Rs[[All, b]];
   chk["E-inv " <> rL[[b]] <> " " <> If[s > 0, "+1", "-1"] <> ": the SAME shift on both sides (R column times Q^-2s, M row times q^2s) gives R . M = A^{-1}_pred(B) again (a consistent relabelling is invisible)", eqB[Rs, Ms]]],
  {b, 7}, {s, {1, -1}}];
(* start-only shift: the start lift N_b -> N_b +- 1 in item 3's start value (R7), everything else unchanged *)
startRow[lab_, eps_, NN_] := Module[{v1 = tab[lab]["vertices"][[1]], L1, dir1, row = ConstantArray[0, 7]},
   L1 = v1[[3]]; dir1 = tab[lab]["crossings"][[1, 1]];
   Switch[cornerType[L1],
    "C", If[lab === "1", row[[6]] = -eps q^(2 NN), row[[6]] = -eps q^(2 NN); row[[7]] = 2 I eps q^(2 NN)],
    "A1", row[[colOfLevel[L1]]] = eps q^(2 NN) If[dir1 === 1, q^2 - 1, 1 + q^2],
    "A2", row[[colOfLevel[L1]]] = eps q^(2 NN) If[dir1 === 1, q^2 - q^-2, q^2 + 1 + q^-2]];
   row];
Do[Module[{Cs = Cder, br},
   Cs[[b]] = Expand[Cs[[b]] + (q^(2 s) - 1) startRow[rL[[b]], 1, dictN[rL[[b]]]]];
   br = badRows[Rtask, Mof[Cs]];
   ctrl["E-ctl start-only " <> rL[[b]] <> " N " <> If[s > 0, "+1", "-1"] <> ": wrong power of q in A^{-1}, rows " <> ts[br], br =!= {}]], {b, 7}, {s, {1, -1}}];
(* the one log inside item 2's C-level values: the plateau gives 2 log(1/r) = x_3 = <alpha_3, X> exactly (the same x_3 as in Part K's
   J_omega = -<alpha_3, X> kappa_C^h); one extra lift there (2 log(1/r) -> x_3 +- 4 pi i) moves every K_C+- by +-4 pi i *)
Do[Module[{Cs, br},
   Cs = Table[Module[{row = Cder[[b]]}, row[[7]] = Expand[row[[7]] + 4 I s (derC[rL[[b]]]["KCp"] + derC[rL[[b]]]["KCm"])]; row], {b, 7}];
   br = badRows[Rtask, Mof[Cs]];
   ctrl["E-ctl plateau log " <> If[s > 0, "+1", "-1"] <> " lift (K_C+- -> K_C+- " <> If[s > 0, "+", "-"] <> " 4 pi i): the 1_C column of A^{-1} no longer matches Part K, rows " <> ts[br], br =!= {}]], {s, {1, -1}}];
Module[{Cs = Cder}, Cs[[5]] = Expand[Cs[[5]] + (q^2 - 1) startRow["2", 1, 3]];
  Print["  example: N_2 = 4 at the start of T[2] would give A^{-1}(ray 3, p6) coefficient ", ts[Expand[q^2 Cs[[5, 5]]]], " instead of ", ts[Expand[q^2 Cder[[5, 5]]]]]];

(* =========================================================================================================================== *)
section["SUMMARY"];
Global`pkgPut[<|"note" -> "agent F7: branch-convention link; exact data of the hand-overs (see f7-check.wls)",
   "labelsTracker" -> trk, "sigma" -> sig, "nb" -> nbDef, "k0" -> k0Def, "N" -> Nvec, "startLift" -> (dictN /@ trk),
   "imEll1000" -> Table[trk[[j]] -> imLoHi[eb[[j]]], {j, 7}], "Rexponents" -> Rexp, "corner" -> cornerOf, "phase" -> bd["phase"], "level" -> bd["level"],
   "Cderived" -> Cder, "RMequalsAinvB" -> eqB[Rtask, Mder], "checks" -> {nPass, nFail}, "controls" -> {nCtrlSeen, nCtrl}|>, F7 <> "data/f7-results.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]];
