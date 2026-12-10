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
(* global-a.wls (agent "global", item 3 second half, 29 Sep 2026; run 2): derive C_derived(q) for the seven canonical thimbles from the corner
   rules of global-lib.wl applied to the strings of target-c (data/e6lr-geometry-table.m), and compare with C_target (target-a, data/e6lr-target.m)
   exactly, entry by entry.  Symbolic in q only (no numerics).
   Inputs taken from other agents: the strings (target-c: vertices, sides, crossing lifts), the lift offsets N_b of the start obstacles (trop-c).
   The start sign eps_b is DERIVED here from the definition of the canonical thimble (tail coefficient A = +A0): the rules transport the start root
   to the far end, where A = (alpha_3-coefficient of the root)/6; trop-c's numerical eps_b is only compared.
   Run 1 (logs/global-a-run1.log) took eps_b from trop-c and found C_derived = C_target except the row of T[1'], which came out as exactly -C_target. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr/global";
Print["global-a.wls  ", DateString[], "  ", $Version];
Global`pkgGet[myDir <> "/global-lib.wl"];

tg = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-target.m"];
gt = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-geometry-table.m"]; tab = gt["table"];
tmod = Global`pkgGet[scr <> "/route2/lr/trop/data/trop-models.m"];
labels = tg["labels"]; CT = tg["Ctarget"]; CTA = tg["CtargetA"]; Rm = tg["R"];
colNames = {"E1^E2", "p1", "E4^E5", "p5", "p6", "W", "R"};
A0 = <|"1" -> 1/6, "1'" -> 1/6, "1''" -> 1/6, "3" -> 1/2, "2" -> 1/3, "2'" -> 1/3, "2''" -> 1/3|>;   (* E6CTailA0 = ptA0 of the production *)

corn = tmod["corners"];
dictTrop = Association[Table[With[{c = corn[key]}, c["label"] -> <|"eps" -> c["dictionary"]["eps"], "N" -> c["dictionary"]["N"],
       "pilotSign" -> c["dictionary"]["pilotSign"], "winvA" -> c["dictionary"]["winvA"]|>], {key, Keys[corn]}]];
section["inputs: the lift N_b of each start (trop-c) and trop-c's eps_b (compared only)"];
Do[Print["  ", StringPadRight[l, 4], " ", ts[dictTrop[l]]], {l, labels}];
chk["N_b integer and equal to n + N_j of the start obstacle j:n of the string (checked again inside deriveRow)", AllTrue[labels, IntegerQ[dictTrop[#]["N"]] &]];

section["the passage rules are invertible and map roots to roots"];
Module[{ok = True},
 Do[Do[Do[Module[{up = passUp[L, n, g], dn},
      dn = passDown[L, n, up[[2]]];
      If[dn[[2]] =!= g || Expand[dn[[1]] + up[[1]]] =!= 0 || ! MemberQ[roots72, up[[2]]], ok = False]], {g, roots72}], {n, -3, 4}], {L, {39, 40, 41, 42, 46}}];
 chk["passDown inverts passUp (root and value) for all 72 roots, gaps -3..4, all five arm corners", ok]];
chk["A2 gap-0 relabelling is the identity on the canonical labels; period 6 in n", piA2[0] === {1, 2, 3} && AllTrue[Range[-6, 6], piA2[# + 6] === piA2[#] &]];

(* ---------- step 1: the start sign from the tail ---------- *)
section["the start sign eps_b from the tail normalisation A = +A0"];
dictOne = Association[Table[l -> <|"eps" -> 1, "N" -> dictTrop[l]["N"]|>, {l, labels}]];
derOne = Association[Table[l -> deriveRow[l, tab, dictOne], {l, labels}]];
chk["every string was parsed (vertices and crossings consistent with the obstacle lifts N_j)", AllTrue[labels, AssociationQ[derOne[#]] &]];
c3 = Association[Table[l -> derOne[l]["gammaEnd"][[3]], {l, labels}]];
epsDer = Association[Table[l -> Sign[c3[l]], {l, labels}]];
Do[Print["  T[", l, "]: final root (eps = +1) ", derOne[l]["gammaEnd"], ", tail A = ", c3[l]/6, ",  production A0 = ", A0[l], "  ->  eps_derived = ", epsDer[l],
   ",  trop-c eps = ", dictTrop[l]["eps"]], {l, labels}];
chk["|A| = |alpha_3-coefficient|/6 of the transported final root equals the production A0 for all seven labels (a check of the transport: A0 is not an input of the rules)",
  AllTrue[labels, Abs[c3[#]]/6 == A0[#] &]];
Print["  labels where the derived eps differs from trop-c's: ", Select[labels, epsDer[#] =!= dictTrop[#]["eps"] &]];

(* ---------- step 2: C_derived ---------- *)
section["C_derived (eps derived)"];
dictDer = Association[Table[l -> <|"eps" -> epsDer[l], "N" -> dictTrop[l]["N"]|>, {l, labels}]];
der = Association[Table[l -> deriveRow[l, tab, dictDer], {l, labels}]];
Cder = Table[der[l]["row"], {l, labels}];
printRow[l_, r_] := Print["  T[", l, "]: ", StringRiffle[ts /@ r, " | "]];
Do[printRow[labels[[b]], Cder[[b]]], {b, 7}];
section["event logs (tag, level, gap or lift, direction, root before, value, root after); roots relative to the canonical chart"];
Do[Print["  --- T[", l, "]"]; Do[Print["     ", ts[ev]], {ev, der[l]["log"]}], {l, labels}];

section["comparison with C_target, entry by entry"];
cmp[Cd_] := Table[Simplify[Cd[[b, c]] - CT[[b, c]]] === 0, {b, 7}, {c, 7}];
M1 = cmp[Cder];
Do[Print["  T[", labels[[b]], "]: ", StringRiffle[Table[colNames[[c]] <> If[M1[[b, c]], " ok", " MISMATCH (" <> ts[Cder[[b, c]]] <> " vs " <> ts[CT[[b, c]]] <> ")"], {c, 7}], "; "]], {b, 7}];
chk["C_derived = C_target in all 49 entries (P columns, the omega_C column W and the pi column R)", And @@ Flatten[M1]];
Print["  C-level structure: coefficient of K_C+ (hairpins at u_1, and the start of T[1]) and of K_C- (the start of T[3]) per thimble:"];
Do[Print["     T[", l, "]: K_C+ ", ts[der[l]["KCp"]], ";  K_C- ", ts[der[l]["KCm"]]], {l, labels}];

section["the trop-c dictionary as given (eps_1' = -1)"];
derTrop = Association[Table[l -> deriveRow[l, tab, Association[Table[k -> <|"eps" -> dictTrop[k]["eps"], "N" -> dictTrop[k]["N"]|>, {k, labels}]]], {l, labels}]];
CTrop = Table[derTrop[l]["row"], {l, labels}];
Print["  rows equal to C_target: ", Select[Range[7], And @@ cmp[CTrop][[#]] &] /. i_Integer :> labels[[i]], ";  rows equal to -C_target: ",
  Select[Range[7], Simplify[CTrop[[#]] + CT[[#]]] === Table[0, 7] &] /. i_Integer :> labels[[i]]];
chk["with trop-c's eps the row of T[1'] is exactly -C_target (and its tail A = -1/6, contradicting A = +A0); all other rows equal C_target",
  Simplify[CTrop[[2]] + CT[[2]]] === Table[0, 7] && Delete[CTrop, 2] === Delete[Cder, 2] && derTrop["1'"]["gammaEnd"][[3]]/6 == -1/6];

(* ---------- structure ---------- *)
section["structure"];
chk["all entries are Laurent polynomials in q with integer coefficients (Gaussian integers in R); no halves",
  AllTrue[Flatten[Cder], PolynomialQ[Expand[# q^20], q] && AllTrue[CoefficientList[Expand[# q^20], q], (IntegerQ[Re[#]] && IntegerQ[Im[#]]) &] &]];
chk["R . C_derived = R . C_target (the ray-side Laurent data of A^{-1}_pred(B))", Simplify[Rm . Cder - Rm . CT] === Table[0, 7, 7]];
chk["labelling A is NOT reproduced (C_derived differs from C_target(A) exactly in rows 1', 1'', 2', 2'')",
  Select[Range[7], Simplify[Cder[[#]] - CTA[[#]]] =!= Table[0, 7] &] === {2, 3, 6, 7}];

(* ---------- sensitivity to the degenerate crossings ---------- *)
section["sensitivity: each degenerate crossing (1/t, all orders) moved to the gap on the other side of the lift it passes just below"];
modTab[l_, i_, j_] := Module[{t2 = tab, rec, cr}, rec = t2[l]; cr = rec["crossings"]; cr[[i, 2, j, 3]] += 2; cr[[i, 2, j, 4]] += 2;
   rec["crossings"] = cr; t2[l] = rec; t2];
sens = {};
Do[Module[{cr = tab[l]["crossings"]},
   Do[Do[If[cr[[i, 2, j, 5]] =!= "regular",
      Module[{d2 = deriveRow[l, modTab[l, i, j], dictDer], changed},
       changed = If[AssociationQ[d2], Simplify[d2["row"] - der[l]["row"]] =!= Table[0, 7], "error"];
       AppendTo[sens, {l, i, cr[[i, 2, j, 1]], cr[[i, 2, j, 5]], changed}];
       Print["  T[", l, "] edge ", i, " level ", cr[[i, 2, j, 1]], " (", cr[[i, 2, j, 5]], ", lifts ", cr[[i, 2, j, 3]], "..", cr[[i, 2, j, 4]], "): moving it one gap up ",
        If[changed === True, "CHANGES the row", "leaves the row unchanged"]]]], {j, Length[cr[[i, 2]]]}], {i, Length[cr]}]], {l, labels}];
Print["  degenerate crossings: ", Length[sens], ";  of them the row depends on the side at ", Count[sens[[All, 5]], True]];

(* ---------- controls ---------- *)
section["controls (each changes ONE rule; eps derived)"];
runWith[o_Association] := Module[{save = $opts, r}, $opts = Join[$opts, o];
   r = Table[Module[{d = deriveRow[l, tab, dictDer]}, If[AssociationQ[d], d["row"], Table[Indeterminate, 7]]], {l, labels}]; $opts = save; r];
nMis[Cd_] := Count[Flatten[Table[Simplify[Cd[[b, c]] - CT[[b, c]]] === 0, {b, 7}, {c, 7}]], False];
ctrlList = {
   {"A1 passages without the (-1)^n relabelling (T_L -> T_+ in every gap)", <|"A1relabel" -> False|>},
   {"A2 passages with the gap-0 relabelling in every gap", <|"A2mode" -> "gap0"|>},
   {"every passage one lift higher (q^{2n} -> q^{2n+2}): a wrong phase rule", <|"liftShift" -> 1|>},
   {"C hairpins one lift higher (q^{2k} -> q^{2k+2}): a wrong phase rule", <|"hairpinShift" -> 1|>},
   {"arm U-turns and passes with the two gaps exchanged", <|"uturnSwap" -> True|>},
   {"no frame transport (root frozen at its start value)", <|"transport" -> False|>},
   {"start frames without the lift-N relabelling (gamma_can = gamma_model)", <|"startRelabel" -> False|>}};
Do[Module[{Cd = runWith[c[[2]]], nm}, nm = nMis[Cd];
   Print["  ", c[[1]], ": ", nm, " of 49 entries mismatch; rows affected: ",
    Select[Range[7], Simplify[Cd[[#]] - CT[[#]]] =!= Table[0, 7] &] /. i_Integer :> labels[[i]]];
   ctrl[c[[1]] <> " produces mismatches", nm > 0]], {c, ctrlList}];

Global`pkgPut[<|"note" -> "agent global (item 3, second half): C_derived(q) from the corner rules of global-lib.wl on the strings of target-c. Rows = thimbles in R's order (labels); columns E1^E2, p1, E4^E5, p5, p6, W, R as in C_target (M_{b,p} = C g_p/z, M_{b,omega} = C_W, z M_{b,1C} = 2 C_W H_{-1-h} + pi C_R). eps derived from the tail (A = +A0); CderivedTropEps uses trop-c's eps (differs only in the sign of row 1').",
   "labels" -> labels, "columns" -> colNames, "Cderived" -> Cder, "Ctarget" -> CT, "match" -> M1, "epsDerived" -> epsDer, "epsTrop" -> dictTrop[[All, "eps"]],
   "CderivedTropEps" -> CTrop, "finalRoots" -> Association[Table[l -> der[l]["gammaEnd"], {l, labels}]],
   "logs" -> Association[Table[l -> der[l]["log"], {l, labels}]],
   "KCplus" -> Association[Table[l -> der[l]["KCp"], {l, labels}]], "KCminus" -> Association[Table[l -> der[l]["KCm"], {l, labels}]],
   "degenerateCrossingSensitivity" -> sens,
   "localValues" -> <|"A1 passage gap n, root gamma (canonical bottom, T_L)" -> "-<gamma,beta> q^(2n) g1", "A2 passage gap n (a,b pairings)" -> "q^(2n)(-(a+b) - a q^2) n even; q^(2n)(-a - (a+b) q^2) n odd",
     "K_A1" -> (q^2 - 1), "K_A2" -> (q^2 - q^-2), "K_A1^in" -> (1 + q^2), "K_A2^in" -> (q^2 + 1 + q^-2), "K_C+" -> "x_3 - 2 H_{-1-h} (Q -> 0)", "K_C-" -> "x_3 - 2 H_{-1-h} + 2 pi i (Q -> 0)",
     "hairpin at u_1, lift k" -> "-<gamma, alpha_3> q^(2k) K_C+"|>|>,
  myDir <> "/data/global-Cderived.m"];
Print["  wrote data/global-Cderived.m"];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
