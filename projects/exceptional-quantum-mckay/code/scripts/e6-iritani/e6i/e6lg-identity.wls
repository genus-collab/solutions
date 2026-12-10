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
(* e6lg-identity.wls : Part K2c -- the Iritani identity  B Gamma_X ch_X = A^{-1} Gamma_Z ch_Z M_K  EXACTLY, for the closed-form A^{-1} of e6lg-apred2.m,
   and symplecticity of U = A B.
   Reduction (main_D subsubsec:proof_identity_general): with v = e^{i pi h/2}, q = v^2, zeta = e^{i pi/12} (w, w^8 - w^4 + 1 = 0) and the reflection formula
   Gamma(-x) Gamma(1+x) = -pi/sin(pi x), every entry of both sides is  pi^2/(z Gamma(-h))  times a rational function of v over Q(zeta_24):
     OP side:  (B Gamma_X)_{k,0} = v^{2k}/(12 sin^2(pi h/2)),   (B Gamma_X)_{k,c} = -(-1)^k v^{2k} sum_n a_{c,n} zeta^{2 n k}/(12 sin pi(f_c + h/2) sin pi(f_c - h/2))
               (the insertion iota_B[c] = sum_n a_{c,n} mu^n with |n|/6 = 1 - 2 f_c; Gf(1-h, n/6) Gamma(f + h/2) Gamma(1 - f + h/2) reflected twice);
     LR side:  (A^{-1} Gamma_Z)_{kp} = L_{kp}(q)/(sin(pi a1 h/2) sin(pi a2 h/2)),  (A^{-1} Gamma_Z)_{k,1C} = -(2 W_k cot(pi h) + R_k)/sin(pi h),
               (A^{-1} Gamma_Z)_{k,omega} = -(z/pi) W_k/sin(pi h), the factor z/pi cancelling against 2 pi i/z in the omega row of ch_Z.
   S1  the OP-side reduction checked numerically against B Gamma_X (Gamma functions) at two h; S2 the LR-side reduction likewise against A^{-1}_closed Gamma_Z;
   S3  the identity entrywise as rational functions of v (numerator reduced modulo Phi_24), labellings A and B; control: one coefficient of L changed;
   S4  U = A B numerically (40 digits) at three (nu, z): U_K = (Gamma_Z ch_Z)^{-1} U Gamma_X ch_X = M_K, and U(-z)^T eta_Z U(z) = eta_X (symplecticity).
   Writes nothing.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Global`pkgSP <> "/e6i";   (* package: the run folder e6i/ of the original runs (inputs under data/e6i/data) *)
dataDir = spDir <> "/data"; E6DIR = If[FileExistsQ[dataDir <> "/e6-group-data.m"], dataDir, Global`pkgData <> "/e6"];
Print["e6lg-identity.wls   ", DateString[]];
gd = Global`pkgGet[E6DIR <> "/e6-group-data.m"]; {chi, invClass, ages} = {"chi", "invClass", "ages"} /. gd;
op = Global`pkgGet[dataDir <> "/e6lg-op.m"]; iotaB = "iotaB" /. op;
rays = Global`pkgGet[dataDir <> "/e6lg-rays.m"]; chosen = "chosen" /. rays;
fr = Global`pkgGet[dataDir <> "/e6lg-frame.m"]; {GammaX, chX, GammaZ, chZ, etaX, etaZ, kAt, kC, wts} = {"GammaX", "chX", "GammaZ", "chZ", "etaX", "etaZ", "kAt", "kC", "wts"} /. fr;
cl = Global`pkgGet[dataDir <> "/e6lg-clusters.m"]; {MKA, MKB} = {"MK", "MKB"} /. cl;
ap = Global`pkgGet[dataDir <> "/e6lg-apred2.m"]; {LPall, LWall, LRall, AclAll} = {"LP", "LW", "LR", "AinvClosed"} /. ap;
cyc = w^8 - w^4 + 1; red[e_] := PolynomialRemainder[Expand[e], cyc, w];
wN = Exp[2 Pi I/24]; toC[e_] := e /. w -> wN;
iw = w^6;                                                                              (* i *)
zeta[r_] := w^Mod[12 r, 24];                                                            (* e^{i pi r}, 12 r integer *)
sinPl[r_, s_] := (zeta[r] v^s - zeta[-r] v^-s)/(2 iw);                                  (* sin(pi (r + s h/2)) *)
sinH[a_] := (v^a - v^-a)/(2 iw);                                                        (* sin(pi a h/2) *)
cotH = iw (v^4 + 1)/(v^4 - 1);                                                          (* cot(pi h) *)
fs = ages[[2 ;; 7, 1]];                                                                 (* f_c for the six twisted sectors *)
chXw = Table[chi[[r, invClass[[c]]]], {c, 7}, {r, 7}];                                  (* exact, in w *)
chk["the w-form of ch_X agrees with e6lg-frame.m", Max[Abs[N[toC[chXw] - chX, 30]]] < 10^-25];

(* ============================== S1  the OP side ============================== *)
section["S1  the OP side: B Gamma_X = pi^2/(z Gamma(-h)) x (rational in v)"];
chk["every insertion monomial of iota_B[c] has |n|/6 = 1 - 2 f_c (so both Beta factors reflect against Gamma_X)", And @@ Flatten[Table[Abs[t[[1]]]/6 == 1 - 2 fs[[c]], {c, 6}, {t, iotaB[[c]]}]]];
BGratOP = Table[Join[{v^(2 k)/(12 sinH[1]^2)},
     Table[-(-1)^k v^(2 k) Sum[t[[2]] w^Mod[2 t[[1]] k, 24], {t, iotaB[[c]]}]/(12 sinPl[fs[[c]], 1] sinPl[fs[[c]], -1]), {c, 6}]], {k, chosen}];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
BtauN[h_, z0_] := N[Table[Join[{Exp[I Pi h k] Gf[-h, 0]/6/z0}, Table[h Exp[I Pi (h - 1) k] Sum[toC[t[[2]]] Exp[I Pi t[[1]] k/6] Gf[1 - h, t[[1]]/6], {t, iotaB[[c]]}]/6, {c, 6}]], {k, chosen}], 50];
Module[{errs = Table[Module[{z0 = 2/h0, lhs, rhs}, lhs = BtauN[h0, z0] . N[GammaX /. {nu -> 1, z -> z0}, 50];
      rhs = N[Pi^2/(z0 Gamma[-h0]) toC[BGratOP /. v -> Exp[I Pi h0/2]], 50]; Max[Abs[lhs - rhs]]/Max[Abs[lhs]]], {h0, {-1/50 - I, 3/10 + I/5}}]},
  Print["  |B Gamma_X - pi^2/(z Gamma(-h)) BGrat| / |B Gamma_X| at h = -1/50 - i, 3/10 + i/5: ", sf /@ errs];
  chk["the OP-side reduction is exact (to 1e-40 at two h)", Max[errs] < 10^-40]];

(* ============================== S2  the LR side ============================== *)
section["S2  the LR side: A^{-1} Gamma_Z = pi^2/(z Gamma(-h)) x (rational in v), the omega column with the factor z/pi"];
LRrat[conv_] := Module[{LP = conv /. LPall, LW = conv /. LWall, LR = conv /. LRall},
   Table[Join[Table[(LP[[p, k]] /. q -> v^2)/(sinH[wts[[p, 1]]] sinH[wts[[p, 2]]]), {p, 5}],
     {-(2 (LW[[k]] /. q -> v^2) cotH + ((LR[[k]] /. q -> v^2) /. Complex[a_, b_] :> a + b iw))/sinH[2], -(LW[[k]] /. q -> v^2)/sinH[2]}], {k, Length[chosen]}]];
(* ch_Z with 2 pi i/z -> 2 i in the omega row: the omega column of LRrat carries z/pi *)
chZrat = Table[Which[k == 7, If[c == 7, 0, 1], c <= 5, v^(2 kAt[[c, k]]), c == 6, v^(2 kC[[k, 1]]), True, 2 iw kC[[k, 2]] v^(2 kC[[k, 1]])], {c, 7}, {k, 7}];
Module[{errs = Flatten[Table[Module[{z0 = 2/h0, Acl = N[(conv /. AclAll) /. {hh -> h0, zz -> 2/h0, q -> Exp[I Pi h0]}, 50], lhs, rr, rhs},
       lhs = Acl . N[GammaZ /. {nu -> 1, z -> z0}, 50];
       rr = N[toC[LRrat[conv] /. v -> Exp[I Pi h0/2]], 50]; rr[[All, 7]] *= z0/Pi;
       rhs = N[Pi^2/(z0 Gamma[-h0]), 50] rr; Max[Abs[lhs - rhs]]/Max[Abs[lhs]]], {conv, {"A", "B"}}, {h0, {-1/50 - I, 3/10 + I/5}}]]},
  Print["  |A^{-1} Gamma_Z - pi^2/(z Gamma(-h)) LRrat| / |.|: ", sf /@ errs];
  chk["the LR-side reduction is exact (to 1e-40, both labellings, two h)", Max[errs] < 10^-40]];
Module[{errs = Table[Module[{z0 = 2/h0, lhs, rhs}, lhs = N[chZ /. {nu -> 1, z -> z0, q -> Exp[I Pi h0]}, 50]; rhs = N[toC[chZrat /. v -> Exp[I Pi h0/2]], 50];
      rhs[[7]] *= Pi/z0; Max[Abs[lhs - rhs]]], {h0, {-1/50 - I, 3/10 + I/5}}]},
  chk["ch_Z = chZrat with the omega row rescaled by pi/z (2 i -> 2 pi i/z)", Max[errs] < 10^-40]];

(* ============================== S3  the identity, exactly ============================== *)
section["S3  the identity B Gamma_X ch_X = A^{-1} Gamma_Z ch_Z M_K as rational functions of v over Q(zeta_24)"];
zeroRat[e_] := Module[{t = Together[e /. Complex[a_, b_] :> a + b iw], nm}, nm = Numerator[t]; red[nm] === 0];
identityDiff[conv_, lrMod_: Identity] := Module[{MK = If[conv === "A", MKA, MKB] /. q -> v^2, lhs, rhs},
   lhs = BGratOP . chXw; rhs = lrMod[LRrat[conv]] . chZrat . MK; lhs - rhs];
Do[Module[{d = identityDiff[conv], z},
   z = Table[zeroRat[d[[i, j]]], {i, 7}, {j, 7}];
   Print["  labelling ", conv, ": entries of the identity verified exactly: ", Count[Flatten[z], True], " of 49", tm[]];
   chk["labelling " <> conv <> ": B Gamma_X ch_X = A^{-1} Gamma_Z ch_Z M_K holds EXACTLY (all 49 entries, rational functions of v over Q(zeta_24))", And @@ Flatten[z]]], {conv, {"A", "B"}}];
ctrl["with the p1 entry of ray 3 changed from q^4 + q^8 to q^4 + q^10 the identity fails in that row",
  Module[{d = identityDiff["A", Function[m, ReplacePart[m, {4, 2} -> (v^8 + v^20)/(sinH[wts[[2, 1]]] sinH[wts[[2, 2]]])]]]}, ! (And @@ Table[zeroRat[d[[4, j]]], {j, 7}])]];
ctrl["with the labelling-B McKay matrix paired with the labelling-A closed form the identity fails",
  Module[{d = BGratOP . chXw - LRrat["A"] . chZrat . (MKB /. q -> v^2)}, ! (And @@ Flatten[Table[zeroRat[d[[i, j]]], {i, 7}, {j, 7}]])]];

(* ============================== S4  U = A B: U_K and symplecticity ============================== *)
section["S4  U = A B numerically: U_K = M_K and U(-z)^T eta_Z U(z) = eta_X"];
Uof[conv_, nu0_, z0_] := Module[{h0 = 2 nu0/z0, Acl, B},
   Acl = N[(conv /. AclAll) /. {hh -> h0, zz -> z0, q -> Exp[I Pi h0]}, 50];
   B = N[Table[Join[{Exp[I Pi h0 k] Gf[-h0, 0]/6/z0}, Table[h0 Exp[I Pi (h0 - 1) k] Sum[toC[t[[2]]] Exp[I Pi t[[1]] k/6] Gf[1 - h0, t[[1]]/6], {t, iotaB[[c]]}]/6, {c, 6}]], {k, chosen}], 50];
   Inverse[Acl] . B];
ev[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0, q -> Exp[2 Pi I nu0/z0]}, 50];
ptsNZ = {{3/10, 1}, {-2/10 + I/20, 1}, {23/100, -3/2 + I/3}};
Do[Module[{res = Table[Module[{nu0 = p[[1]], z0 = p[[2]], U, Um, UK, sy, mk = If[conv === "A", MKA, MKB]},
       U = Uof[conv, nu0, z0]; Um = Uof[conv, nu0, -z0];
       UK = Inverse[ev[GammaZ . chZ, nu0, z0]] . U . ev[GammaX . chX, nu0, z0];
       sy = Transpose[Um] . ev[etaZ, nu0, z0] . U - ev[etaX, nu0, z0];
       {Max[Abs[UK - ev[mk, nu0, z0]]], Max[Abs[sy]]/Max[Abs[ev[etaX, nu0, z0]]]}], {p, ptsNZ}]},
   Print["  labelling ", conv, ": at (nu, z) = ", ptsNZ, ":  |U_K - M_K| ", sf /@ res[[All, 1]], ";  symplecticity residual ", sf /@ res[[All, 2]]];
   chk["labelling " <> conv <> ": U_K = M_K to 1e-35 at three (nu, z)", Max[res[[All, 1]]] < 10^-35];
   chk["labelling " <> conv <> ": U(-z)^T eta_Z U(z) = eta_X to 1e-35 at three (nu, z) (symplecticity)", Max[res[[All, 2]]] < 10^-35]], {conv, {"A", "B"}}];
ctrl["symplecticity fails with eta_X made diagonal", Module[{nu0 = 3/10, z0 = 1, U, Um, eX = ev[etaX, 3/10, 1]},
   U = Uof["A", nu0, z0]; Um = Uof["A", nu0, -z0]; eX[[4, 5]] = 0; eX[[5, 4]] = 0; eX[[4, 4]] = 1/6; eX[[5, 5]] = 1/6;
   Max[Abs[Transpose[Um] . ev[etaZ, nu0, z0] . U - eX]] > 10^-3]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
