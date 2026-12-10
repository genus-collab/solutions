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
(* v-assemble.wls (agent verify, 29 Sep 2026): ITEM (1), the independent assembly
       A^{-1}_derived(h) = R(q) . M(h),   M(h) = the thimble coefficients in the J-basis, built from the formal local-integral sums of v-rules.wls,
   with every local integral in its RAW Beta form (derived here from the integral definitions of conventions.md, not copied from agent corner):
     K_A1    = i q 2^{-2h} sqrt(pi) Gamma(1/2 - h)/Gamma(1 - h)            (y-substitution T = 1/2 + i y)
     K_A1in  = (q/2) Gamma(h)^2/Gamma(2h)                                  (half of B(h, h))
     K_A2    = -2 i sin(pi h) Gamma(-3h) Gamma(1 + h)/Gamma(1 - 2h)        (the two banks of the cut [1, oo) of (1 - T)^h)
     K_A2in  = Gamma(2h) Gamma(1 + h)/Gamma(1 + 3h)                         (B(2h, 1 + h))
     P0[T_L] = -Gamma(1 - 2h) Gamma(h)/Gamma(1 - h)                         (-B(1 - 2h, h))
     P0[T_1] = q Gamma(-3h) Gamma(1 + h)/Gamma(1 - 2h),  P0[T_2] = q^2 B(2h, -3h),  P0[T_3] = B(2h, -3h)
     K_C+    -> x3 - 2 H_{-1-h},  K_C- -> x3 - 2 H_{-1-h} + 2 pi i   (Q -> 0)
   J-basis: J_p = z kappa_p^h, J_1C = z kappa_C^h, J_omega = -x3 kappa_C^h (x3 = <alpha_3, X>), z = 2/h, q = e^{i pi h}.
   Steps:
   S1  the nine local identities raw form = Laurent(q) x G_p, PROVED symbolically (Gamma recursion, Legendre duplication, reflection, then exponentials);
   S2  A^{-1}_derived = R . M symbolically; with S1 the comparison with Part K's closed form (e6lg-apred2.m, labelling B) is exact algebra in q and H;
   S3  numerically, from the RAW forms (S1 not used), at h = -1/50 - i, -1/50 + i/2, -3/10 + i/5, -1/30 + i/20 (50 digits);
   S4  against the cluster fit (e6-fit.m, h = -1/50 - i) and agent target's per-thimble fits;
   controls: labelling A, trop-c's eps_{1'}, exchanged Gamma factor, H_h for H_{-1-h}, R_A1 without the q-lift. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, ToString[ScientificForm[v, 3], OutputForm]]];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr/verify";
Print["v-assemble.wls  ", DateString[], "  ", $Version];

vr = Global`pkgGet[myDir <> "/data/v-rules.m"];
ap = Global`pkgGet[scr <> "/e6i/data/e6lg-apred2.m"]; Acl = "AinvClosed" /. ap; wts = "wts" /. ap;
gl = Global`pkgGet[scr <> "/route2/lr/global/data/global-Cderived.m"];
labels = vr["labels"]; colOrder = {"E1^E2", "p1", "E4^E5", "p5", "p6"}; levelOfCol = <|"E1^E2" -> 39, "p1" -> 41, "E4^E5" -> 40, "p5" -> 46, "p6" -> 42|>;
typeOfCol = <|"E1^E2" -> "A1", "p1" -> "A2", "E4^E5" -> "A1", "p5" -> "A2", "p6" -> "A1"|>;

(* ---------- the raw local integrals (h symbolic; q = Exp[I Pi h]) ---------- *)
qq = Exp[I Pi h];
raw = <|kA1 -> I qq 2^(-2 h) Sqrt[Pi] Gamma[1/2 - h]/Gamma[1 - h], kA1in -> (qq/2) Gamma[h]^2/Gamma[2 h],
   kA2 -> -2 I Sin[Pi h] Gamma[-3 h] Gamma[1 + h]/Gamma[1 - 2 h], kA2in -> Gamma[2 h] Gamma[1 + h]/Gamma[1 + 3 h],
   pA1L -> -Gamma[1 - 2 h] Gamma[h]/Gamma[1 - h], pA2[1] -> qq Gamma[-3 h] Gamma[1 + h]/Gamma[1 - 2 h],
   pA2[2] -> qq^2 Gamma[2 h] Gamma[-3 h]/Gamma[-h], pA2[3] -> Gamma[2 h] Gamma[-3 h]/Gamma[-h]|>;
G1 = Gamma[h] Gamma[-2 h]/Gamma[-h]; G2 = Gamma[2 h] Gamma[-3 h]/Gamma[-h];
laur = <|kA1 -> {q^2 - 1, G1}, kA1in -> {1 + q^2, G1}, kA2 -> {q^2 - q^-2, G2}, kA2in -> {q^2 + 1 + q^-2, G2}, pA1L -> {-2, G1},
   pA2[1] -> {-(1 + q^2), G2}, pA2[2] -> {q^2, G2}, pA2[3] -> {1, G2}|>;

section["S1: the nine local identities raw = Laurent(q) x G_p, symbolically"];
(* rewriting to Gamma(a h), a > 0, and trigonometric functions: Gamma(1 + x) = x Gamma(x); Legendre duplication for Gamma(1/2 + x);
   reflection Gamma(-a h) = -pi/(a h sin(pi a h) Gamma(a h)) *)
canon[e_] := Module[{x = e},
   x = x //. {Gamma[1 + a_. h] :> a h Gamma[a h], Gamma[1/2 + a_. h] :> Sqrt[Pi] 2^(1 - 2 a h) Gamma[2 a h]/Gamma[a h]};
   x = x /. Gamma[a_?Negative h] :> -Pi/((-a) h Sin[Pi (-a) h] Gamma[(-a) h]);
   x];
idOK = Table[Module[{r = canon[raw[k]]/canon[(laur[k][[1]] /. q -> qq) laur[k][[2]]], s},
    s = Simplify[TrigToExp[Simplify[r]]];
    Print["  ", k, ":  raw/(Laurent x G) reduces to ", ts[s]];
    s === 1], {k, Keys[raw]}];
chk["all nine identities raw = Laurent(q) x G_p hold symbolically (Gamma recursion, duplication, reflection)", And @@ idOK];
Module[{hs = {-1/50 - I, 1/7 + 2 I/3, -3/10 + I/5, -0.37 + 1.3 I, 0.11 - 0.4 I}, dev},
 dev = Max[Table[Abs[N[(raw[k] /. h -> hv)/((laur[k][[1]] /. q -> Exp[I Pi hv]) (laur[k][[2]] /. h -> hv)) - 1, 50]], {k, Keys[raw]}, {hv, SetPrecision[hs, 60]}]];
 Print["  the same numerically at 5 complex h (60 digits): max |ratio - 1| = ", e2[dev]];
 chk["numerical confirmation of S1 at 5 complex h to 1e-45", dev < 10^-45]];
chk["the plateau constant: 2 psi(1) - 2 psi(-h) = -2 H_{-1-h} (the log case of the Gauss connection formula with a = b = -h)",
  FullSimplify[2 PolyGamma[1] - 2 PolyGamma[-h] + 2 HarmonicNumber[-1 - h]] === 0];
ctrl["the exchanged Gamma factor is not an identity: raw K_A1 / ((q^2 - 1) G2) is not 1",
  Abs[N[(raw[kA1]/((qq^2 - 1) G2)) /. h -> -3/10 + I/5, 30] - 1] > 10^-3];

section["S2: the symbolic assembly"];
Rsym = {{0, 1, 1, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 1, 0}, {0, 0, -q^2, q^2, 0, 0, 0}, {0, 0, 0, 0, q^2, 0, 0}, {q^4, 0, q^4, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 0, q^4}, {-q^6, 0, 0, q^6, 0, 0, 0}};
Print["  R (rows rays 0..6 from the ray decomposition of the task: Pi_0 = T[1'] + T[1''], Pi_1 = T[2'], Pi_2 = Q^2 (T[3] - T[1'']), Pi_3 = Q^2 T[2], Pi_4 = Q^4 (T[1] + T[1'']), Pi_5 = Q^4 T[2''], Pi_6 = Q^6 (T[3] - T[1])); det R = ",
  ts[Factor[Det[Rsym]]]];
chk["det R = 2 q^18", Expand[Det[Rsym] - 2 q^18] === 0];
tg = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-target.m"];
chk["my R equals agent target's R", Expand[Rsym - tg["R"]] === ConstantArray[0, {7, 7}]];
(* M in the J-basis: columns P1..P5 (E1^E2, p1, E4^E5, p5, p6), 1_C, omega_C *)
acc = vr["acc"];
Hs = HarmonicNumber[-1 - h];
(* (a) with the Laurent forms (S1 proved): the P entries are Laurent(q) x G_p/z *)
MLaur[l_] := Module[{a = acc[l], cp, cm, rowP},
   rowP = Table[Expand[a[levelOfCol[c]] /. Table[k -> laur[k][[1]], {k, Keys[laur]}]], {c, colOrder}];
   cp = a["Cp"] /. {kCp -> 1}; cm = a["Cm"] /. {kCm -> 1};
   Join[rowP, {Expand[-2 Hs (cp + cm) + 2 Pi I cm] (* z times the 1_C entry *), Expand[-(cp + cm)] (* omega entry *)}]];
ML = Table[MLaur[l], {l, labels}];
AL = Expand[Rsym . ML];      (* rows rays; P columns in units of G_p/z; column 6 = z A_{1C}; column 7 = A_omega *)
(* the closed form in the same units *)
colG[p_] := Gamma[-wts[[p, 1]] hh/2] Gamma[-wts[[p, 2]] hh/2]/(zz Gamma[-hh]);
AclB = "B" /. Acl; AclA = "A" /. Acl;
unitsOf[Ac_] := Table[Join[Table[Simplify[Ac[[k, p]]/colG[p]], {p, 5}], {Expand[zz Ac[[k, 6]]] /. hh -> h, Ac[[k, 7]]}], {k, 7}];
UB = unitsOf[AclB]; UA = unitsOf[AclA];
chk["the closed form's P entries are Laurent polynomials in q times the column factor Gamma(-a1 h/2) Gamma(-a2 h/2)/(z Gamma(-h)) of e6lg-apred2.m (no residual h)",
  FreeQ[UB[[All, 1 ;; 5]], hh | zz | Gamma]];
chk["the tangent weights of e6lg-apred2.m give G1 at E1^E2, E4^E5, p6 and G2 at p1, p5 (as used in the corner integrals)",
  Table[Simplify[(colG[p] zz /. hh -> h) - If[typeOfCol[colOrder[[p]]] === "A1", G1, G2]], {p, 5}] === {0, 0, 0, 0, 0}];
diffB = Table[Expand[AL[[k, c]] - UB[[k, c]]], {k, 7}, {c, 7}];
Print["  A^{-1}_derived (rows rays 0..6; P columns in units of G_p/z; z x 1_C; omega):"];
Do[Print["    ray ", k - 1, ": ", ts[AL[[k]]]], {k, 7}];
chk["A^{-1}_derived = A^{-1}_pred(B) EXACTLY, all 49 entries (exact algebra in q and H_{-1-h}, given S1)", diffB === ConstantArray[0, {7, 7}]];
ctrl["A^{-1}_derived differs from the closed form in labelling A", Expand[AL - UA] =!= ConstantArray[0, {7, 7}]];
Print["  rays where A and B differ: ", Select[Range[0, 6], Expand[AL[[# + 1]] - UA[[# + 1]]] =!= ConstantArray[0, 7] &]];
(* (b) the per-thimble matrix against agent global's C_derived (same object, different code) *)
chk["per thimble, M in Laurent units equals agent global's C_derived (P columns, W = omega entry, z 1_C = 2 W H + pi R)",
  And @@ Table[Module[{c = gl["Cderived"][[b]]}, Expand[ML[[b]] - Join[c[[1 ;; 5]], {2 c[[6]] Hs + Pi c[[7]], c[[6]]}]] === ConstantArray[0, 7]], {b, 7}]];

section["S3: numerics from the RAW forms (S1 not used) against the closed form, 50 digits"];
MrawNum[l_, hv_] := Module[{a = acc[l], sub, cp, cm, zv = 2/hv, Hv},
   sub = Table[k -> (raw[k] /. h -> hv), {k, Keys[raw]}]; Hv = HarmonicNumber[-1 - hv];
   cp = a["Cp"] /. kCp -> 1 /. q -> Exp[I Pi hv]; cm = a["Cm"] /. kCm -> 1 /. q -> Exp[I Pi hv];
   N[Join[Table[(a[levelOfCol[c]] /. sub /. q -> Exp[I Pi hv])/zv, {c, colOrder}], {(-2 Hv (cp + cm) + 2 Pi I cm)/zv, -(cp + cm)}], 60]];
AderNum[hv_] := N[(Rsym /. q -> Exp[I Pi hv]) . Table[MrawNum[l, hv], {l, labels}], 55];
AclNum[Ac_, hv_] := N[Ac /. {hh -> hv, zz -> 2/hv, q -> Exp[I Pi hv]}, 55];
rowDev[A1_, A2_] := Max[Table[Max[Abs[A1[[k]] - A2[[k]]]]/Max[Abs[A2[[k]]]], {k, 7}]];
hList = {-1/50 - I, -1/50 + I/2, -3/10 + I/5, -1/30 + I/20};
Do[Module[{ad = AderNum[hv], dB, dA},
   dB = rowDev[ad, AclNum[AclB, hv]]; dA = rowDev[ad, AclNum[AclA, hv]];
   Print["  h = ", ts[hv], ":  max_row |A_derived - A_pred(B)|/|row| = ", e2[dB], ";  against labelling A: ", e2[dA]];
   chk["h = " <> ts[hv] <> ": A^{-1}_derived (raw Beta forms) = A^{-1}_pred(B) to 1e-40", dB < 10^-40];
   ctrl["h = " <> ts[hv] <> ": labelling A misses by more than 1e-3", dA > 10^-3]], {hv, hList}];
(* the other controls at h = -3/10 + i/5 *)
Module[{hv = -3/10 + I/5, ref, bad},
 ref = AclNum[AclB, hv];
 bad = Module[{m = Table[MrawNum[l, hv], {l, labels}]}, m[[2]] = -m[[2]]; N[(Rsym /. q -> Exp[I Pi hv]) . m, 50]];
 ctrl["trop-c's eps_{1'} = -1 (row T[1'] negated) misses the closed form by more than 1e-3", rowDev[bad, ref] > 10^-3];
 bad = Module[{m = Table[MrawNum[l, hv], {l, labels}]}, m[[All, 6]] = m[[All, 6]] + Table[2 (HarmonicNumber[-1 - hv] - HarmonicNumber[hv]) (-m[[b, 7]])/(2/hv), {b, 7}];
   N[(Rsym /. q -> Exp[I Pi hv]) . m, 50]];
 ctrl["H_h in place of H_{-1-h} misses by more than 1e-3", rowDev[bad, ref] > 10^-3];
 bad = Module[{m = Table[MrawNum[l, hv], {l, labels}]}, m[[All, 1 ;; 5]] = m[[All, 1 ;; 5]] Exp[2 Pi I hv]; N[(Rsym /. q -> Exp[I Pi hv]) . m, 50]];
 ctrl["every isolated-point piece one lift higher (x q^2) misses by more than 1e-3", rowDev[bad, ref] > 10^-3]];

section["S4: against the cluster fit (e6-fit.m, h = -1/50 - i) and agent target's per-thimble fits"];
fit = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-fit.m"];
Module[{hv = fit["h"], af = fit["AinvFitJ"], ad, dv, dvA, dvRows},
 ad = AderNum[hv];
 dvRows = Table[Max[Abs[ad[[k]] - af[[k]]]]/Max[Abs[ad[[k]]]], {k, 7}];
 dv = Max[dvRows]; dvA = rowDev[AclNum[AclA, hv], af];
 Print["  fit: h = ", ts[hv], ", Tmin ", fit["Tmin"], ", mMax ", fit["mMax"], ", verdict ", fit["verdict"]];
 Print["  per ray |A_derived - A_fit|/|row|: ", e2 /@ dvRows];
 Print["  entrywise relative (entries above 1e-8 of the row): ",
  e2[Max[Table[If[Abs[ad[[k, c]]] > 10^-8 Max[Abs[ad[[k]]]], Abs[ad[[k, c]] - af[[k, c]]]/Abs[ad[[k, c]]], 0], {k, 7}, {c, 7}]]]];
 chk["A^{-1}_derived equals the cluster fit to 1e-12 per row (the fit's own stability is ~1e-14 to 1e-9)", dv < 10^-12];
 ctrl["labelling A misses the cluster fit by more than 1e-3", dvA > 10^-3]];
tf = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-thimble-fit.m"];
Print["  agent target's per-thimble fit file: keys ", Keys[tf], "; fits keys ", If[AssociationQ[tf["fits"]], Keys[tf["fits"]], Head[tf["fits"]]]];
Module[{hv = -1/50 - I, md, fitsP, ok = False, dmax},
 md = Table[MrawNum[l, hv], {l, labels}];
 fitsP = Quiet[Check[tf["fits"][[1]], None]];
 If[AssociationQ[fitsP] && KeyExistsQ[fitsP, "Mfit"],
  dmax = Max[Table[Max[Abs[md[[b]] - fitsP["Mfit"][[b]]]]/Max[Abs[md[[b]]]], {b, 7}]];
  Print["  per-thimble: max_b |M_derived - M_fit|/|row| (primary window) = ", e2[dmax]];
  chk["per thimble, M_derived equals agent target's primary per-thimble fit to 1e-10 per row", dmax < 10^-10],
  Print["  (per-thimble fit structure: ", Short[InputForm[fitsP], 3], ")"]]];

Global`pkgPut[<|"note" -> "agent verify: A^{-1}_derived = R . M from v-rules.m; P columns in units of G_p/z, column 6 = z A_{1C}, column 7 = A_omega; equals A^{-1}_pred(B) exactly.",
   "AinvDerivedUnits" -> AL, "Mthimble" -> ML, "R" -> Rsym, "raw" -> raw, "laurent" -> laur|>, myDir <> "/data/v-assemble.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
