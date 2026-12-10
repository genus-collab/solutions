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
(* v-rules.wls (agent verify, 29 Sep 2026): an INDEPENDENT re-implementation of the corner-composition rules of item 3 (agent global's R0-R9, stated in its
   report and in trop's conventions.md), written from the rule statements, not from global-lib.wl.  Differences of implementation:
   - the A2 relabellings are realised as Weyl-group words in the two arm reflections, found by search and verified on the c-vector (sheet weights),
     not by global's c-vector reconstruction formula;
   - the values are kept as FORMAL local integrals (symbols kA1, kA1in, kA2, kA2in, pA1L, pA2[i], kCp, kCm), each multiplied by its q-power and pairing;
     no Laurent form of any local integral is used here;
   - start lifts N_b are read from the start vertex's q-exponent e (A1: (e-1)/2, A2 and C: e/2), and compared with trop's N_j + n.
   Input: the strings of target-c (data/e6lr-geometry-table.m: vertices, sides, crossing lifts; the Ctarget fields are NOT read).
   Output: data/v-rules.m with, per thimble, the formal sums per level and the event list.  Then compares event by event with global's logs and, after
   substituting the Laurent forms, with global's C_derived (the comparison with the closed form is v-assemble.wls). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr/verify";
Print["v-rules.wls  ", DateString[], "  ", $Version];

gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];
Cart = "Cart" /. gd; posRoots = "posRoots" /. gd; allRoots = Join[posRoots, -posRoots];
gt = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-geometry-table.m"]; tab = gt["table"];
gl = Global`pkgGet[scr <> "/route2/lr/global/data/global-Cderived.m"];
labels = {"1", "1'", "1''", "3", "2", "2'", "2''"};

al[i_] := UnitVector[6, i];
pr[a_, b_] := a . Cart . b;
sRef[b_][g_] := g - pr[g, b] b;
ctype = <|38 -> "C", 39 -> "A1", 40 -> "A1", 41 -> "A2", 42 -> "A1", 46 -> "A2"|>;
betaA1 = <|39 -> al[2], 40 -> al[4], 42 -> al[6]|>;
armA2 = <|41 -> {al[1], al[2]}, 46 -> {al[5], al[4]}|>;       (* e^{<r1,X'>} = e1/e2, e^{<r2,X'>} = e2/e3 *)
levelOfCol = <|"E1^E2" -> 39, "p1" -> 41, "E4^E5" -> 40, "p5" -> 46, "p6" -> 42|>;
colOrder = {"E1^E2", "p1", "E4^E5", "p5", "p6"};
Nj = <|"2" -> 3, "2''" -> 2, "2'" -> 2, "1" -> 0, "1'" -> 3, "1''" -> 3, "3" -> 3|>;   (* trop conventions.md, compared only *)
obsLab = {"2", "2''", "2'", "1", "1'", "1''", "3"};

(* ---- A2: sheet weights (c-vector) and Weyl words ---- *)
cvec[g_, {r1_, r2_}] := With[{a = pr[g, r1], b = pr[g, r2]}, {(2 a + b)/3, (b - a)/3, -(a + 2 b)/3}];
words = {{}, {1}, {2}, {1, 2}, {2, 1}, {1, 2, 1}};
applyWord[w_, g_, arm_] := Fold[sRef[arm[[#2]]][#1] &, g, Reverse[w]];     (* w = {i1, i2, ..}: s_{i1} s_{i2} .. g *)
(* the root whose sheet weights are the permuted ones: new c'[[pi[[i]]]] = c[[i]] (sheet i of the old chart is sheet pi[[i]] of the new chart) *)
permRoot[g_, arm_, pi_] := Module[{c = cvec[g, arm], cn = {0, 0, 0}, hits},
   Do[cn[[pi[[i]]]] = c[[i]], {i, 3}];
   hits = Select[words, cvec[applyWord[#, g, arm], arm] == cn &];
   If[hits === {}, Throw[{"no Weyl word", g, pi}]];
   applyWord[First[hits], g, arm]];
idxTop[k_] := {2, 3, 1}[[Mod[k, 3] + 1]];           (* top canonical chart: (e1, e2, e3) = (T^(2), T^(0), T^(1)) *)
piGap[n_] := {idxTop[2 - n], If[EvenQ[n], idxTop[-n], idxTop[1 - n]], If[EvenQ[n], idxTop[1 - n], idxTop[-n]]};

(* ---- passages: value as a formal local integral; root transported ---- *)
upA1[L_, n_, g_] := {pr[g, betaA1[L]]/2 q^(2 n) pA1L, If[OddQ[n], sRef[betaA1[L]][g], g]};
upA2[L_, n_, g_] := Module[{arm = armA2[L], c, sg},
   c = cvec[g, arm]; sg = If[OddQ[n], {1, 3, 2}, {1, 2, 3}];
   {q^(2 n) Sum[c[[i]] pA2[sg[[i]]], {i, 3}], permRoot[g, arm, piGap[n]]}];
up[L_, n_, g_] := Switch[ctype[L], "A1", upA1[L, n, g], "A2", upA2[L, n, g]];
(* downward passage: the bottom root is the unique root whose upward passage gives the top root *)
down[L_, n_, gTop_] := Module[{cands, gb},
   cands = Switch[ctype[L], "A1", {gTop, sRef[betaA1[L]][gTop]}, "A2", Table[applyWord[w, gTop, armA2[L]], {w, words}]];
   cands = Select[DeleteDuplicates[cands], up[L, n, #][[2]] === gTop &];
   If[Length[cands] =!= 1, Throw[{"down passage not unique", L, n, gTop, cands}]];
   gb = First[cands]; {-up[L, n, gb][[1]], gb}];

(* ---- one string ---- *)
liftOf[L_, e_] := Switch[ctype[L], "A1", (e - 1)/2, "A2", e/2, "C", e/2];
gapA[L_, eLow_] := Switch[ctype[L], "A1", If[OddQ[eLow], (eLow + 1)/2, Throw[{"A1 crossing at even e", L, eLow}]], "A2", If[EvenQ[eLow], eLow/2, Throw[{"A2 crossing at odd e", L, eLow}]]];
runString[lab_, eps_] := Catch[Module[{rec = tab[lab], vs, cr, nv, g, ev = {}, acc, L1, e1, N1, dir1, v, L, e, side, k, dIn, dOut, above, below, jn,
     addP, pass},
    vs = rec["vertices"]; cr = rec["crossings"]; nv = Length[vs];
    If[Length[cr] =!= nv, Throw[{"edge count", lab}]];
    acc = Association[Table[L -> 0, {L, {39, 40, 41, 42, 46}}]]; acc["Cp"] = 0; acc["Cm"] = 0;
    pass[L_, n_, d_, tag_] := Module[{r = If[d === 1, up[L, n, g], down[L, n, g]]},
      If[! MemberQ[allRoots, r[[2]]], Throw[{"not a root", lab, L, n, r[[2]]}]];
      AppendTo[ev, {tag, L, n, If[d === 1, "up", "down"], g, r[[1]], r[[2]]}]; acc[L] += r[[1]]; g = r[[2]]];
    (* start *)
    {L1, e1} = {vs[[1, 3]], vs[[1, 5]]}; N1 = liftOf[L1, e1]; dir1 = cr[[1, 1]];
    jn = ToExpression[StringSplit[vs[[1, 1]], ":"]];
    If[obsLab[[jn[[1]]]] =!= lab || N1 =!= jn[[2]] + Nj[lab], Throw[{"start lift inconsistent with trop N_j", lab, N1, jn}]];
    Switch[ctype[L1],
     "C", g = eps al[3]; If[lab === "1", acc["Cp"] += eps q^(2 N1) kCp, acc["Cm"] += eps q^(2 N1) kCm],
     "A1", With[{b = betaA1[L1]},
       If[dir1 === 1, g = If[OddQ[N1], sRef[b][eps b], eps b]; acc[L1] += eps q^(2 N1) kA1,
        g = eps b; acc[L1] += eps q^(2 N1) kA1in]],
     "A2", With[{arm = armA2[L1]},
       If[dir1 === 1, g = permRoot[eps arm[[1]], arm, {idxTop[-N1], idxTop[2 - N1], idxTop[1 - N1]}]; acc[L1] += eps q^(2 N1) kA2,
        g = permRoot[eps arm[[1]], arm, If[OddQ[N1], {1, 3, 2}, {1, 2, 3}]]; acc[L1] += eps q^(2 N1) kA2in]]];
    AppendTo[ev, {"start", L1, N1, If[dir1 === 1, "out", "in"], eps, Null, g}];
    Do[
     Do[pass[c[[1]], gapA[c[[1]], c[[3]]], cr[[i, 1]], "cross(" <> c[[5]] <> ")"], {c, cr[[i, 2]]}];
     If[i < nv,
      v = vs[[i + 1]]; {L, e, side} = {v[[3]], v[[5]], v[[6]]}; k = liftOf[L, e]; dIn = cr[[i, 1]]; dOut = cr[[i + 1, 1]];
      jn = ToExpression[StringSplit[v[[1]], ":"]];
      If[k =!= jn[[2]] + Nj[obsLab[[jn[[1]]]]], Throw[{"vertex lift inconsistent", lab, v}]];
      If[ctype[L] === "C",
       If[! (dIn === -1 && dOut === 1 && side === 1), Throw[{"C vertex is not a ccw hairpin", lab, v}]];
       AppendTo[ev, {"hairpin", L, k, "ccw", g, -pr[g, al[3]] q^(2 k) kCp, sRef[al[3]][g]}];
       acc["Cp"] += -pr[g, al[3]] q^(2 k) kCp; g = sRef[al[3]][g],
       If[ctype[L] === "A1", above = k + 1; below = k, above = k; below = k - 1];
       Which[
        dIn === 1 && dOut === -1, If[side === -1, pass[L, above, 1, "uturn"]; pass[L, below, -1, "uturn"], pass[L, below, 1, "uturn"]; pass[L, above, -1, "uturn"]],
        dIn === -1 && dOut === 1, If[side === 1, pass[L, above, -1, "uturn"]; pass[L, below, 1, "uturn"], pass[L, below, -1, "uturn"]; pass[L, above, 1, "uturn"]],
        dIn === 1 && dOut === 1, pass[L, If[side === 1, below, above], 1, "pass"],
        dIn === -1 && dOut === -1, pass[L, If[side === 1, above, below], -1, "pass"]]]],
     {i, nv}];
    <|"acc" -> Map[Expand, acc], "events" -> ev, "gEnd" -> g, "Aend" -> g[[3]]/6|>]];

A0 = <|"1" -> 1/6, "1'" -> 1/6, "1''" -> 1/6, "3" -> 1/2, "2" -> 1/3, "2'" -> 1/3, "2''" -> 1/3|>;   (* production tail coefficients (E6CTailA0) *)
section["the start sign from the tail (A = +A0), eps = +1 trial"];
trial = Association[Table[l -> runString[l, 1], {l, labels}]];
chk["every string was processed (start and vertex lifts consistent with trop's N_j; every transported vector is a root)", AllTrue[labels, AssociationQ[trial[#]] &]];
If[! AllTrue[labels, AssociationQ[trial[#]] &], Print[trial]; Exit[1]];
epsV = Association[Table[l -> Sign[trial[l]["Aend"]], {l, labels}]];
Do[Print["  T[", l, "]: final root ", trial[l]["gEnd"], ", A = ", trial[l]["Aend"], " (A0 = ", A0[l], ") -> eps = ", epsV[l]], {l, labels}];
chk["|A_end| = A0 for all seven labels (a check of the transport; A0 is not an input of the rules)", AllTrue[labels, Abs[trial[#]["Aend"]] == A0[#] &]];
chk["eps = +1 for all seven labels (agent global and agent corner found the same; trop-c had -1 for 1')", Values[epsV] === ConstantArray[1, 7]];

res = Association[Table[l -> runString[l, epsV[l]], {l, labels}]];

section["formal sums per thimble (coefficients of the local integrals, per level)"];
Do[Print["  T[", l, "]:"]; Do[Print["     ", k, ": ", ts[res[l]["acc"][k]]], {k, Keys[res[l]["acc"]]}], {l, labels}];

(* ---- comparison with agent global ---- *)
section["event-by-event comparison with agent global's logs (level, gap, direction, roots before and after, value in Laurent units)"];
laurent = {kA1 -> q^2 - 1, kA1in -> 1 + q^2, kA2 -> q^2 - q^-2, kA2in -> q^2 + 1 + q^-2, pA1L -> -2, pA2[1] -> -(1 + q^2), pA2[2] -> q^2, pA2[3] -> 1, kCp -> 1, kCm -> 1};
glLogs = gl["logs"];
evCmp = Table[Module[{mine = res[l]["events"], his = glLogs[l], okLen, okEv},
    okLen = Length[mine] === Length[his];
    okEv = okLen && And @@ Table[Module[{m = mine[[i]], g = his[[i]]},
         If[m[[1]] === "start", m[[2]] == g[[2]] && m[[3]] == g[[3]] && m[[4]] === g[[4]] && m[[7]] === g[[7]],
          m[[2]] == g[[2]] && m[[3]] == g[[3]] && m[[5]] === g[[5]] && m[[7]] === g[[7]] && Expand[(m[[6]] /. laurent) - g[[6]]] === 0 &&
           (m[[4]] === g[[4]] || (m[[1]] === "hairpin"))]], {i, Length[mine]}];
    Print["  T[", l, "]: ", Length[mine], " events (global: ", Length[his], "), identical: ", okEv];
    okEv], {l, labels}];
chk["my events (type, level, gap/lift, direction, roots, values) equal agent global's logs for all seven thimbles", And @@ evCmp];

section["C_derived from the formal sums (Laurent forms substituted) against agent global's C_derived"];
rowOf[l_] := Module[{a = res[l]["acc"] /. laurent}, Expand[Join[Table[a[levelOfCol[c]], {c, colOrder}], {-(a["Cp"] + a["Cm"]), 2 I a["Cm"]}]]];
Cmine = Table[rowOf[l], {l, labels}];
Do[Print["  T[", labels[[b]], "]: ", ts[Cmine[[b]]]], {b, 7}];
chk["my C equals agent global's C_derived in all 49 entries", Simplify[Cmine - gl["Cderived"]] === ConstantArray[0, {7, 7}]];
chk["the K_C- coefficient is nonzero only for T[3] (q^6) and the K_C+ coefficients equal global's",
  Table[Expand[res[l]["acc"]["Cm"] /. kCm -> 1], {l, labels}] === {0, 0, 0, q^6, 0, 0, 0} &&
   Table[Expand[res[l]["acc"]["Cp"] /. kCp -> 1], {l, labels}] === Table[Expand[gl["KCplus"][l]], {l, labels}]];

section["controls"];
Module[{resT, CT},
 resT = Association[Table[l -> runString[l, If[l === "1'", -1, 1]], {l, labels}]];
 CT = Table[Module[{a = resT[l]["acc"] /. laurent}, Expand[Join[Table[a[levelOfCol[c]], {c, colOrder}], {-(a["Cp"] + a["Cm"]), 2 I a["Cm"]}]]], {l, labels}];
 ctrl["trop-c's eps_{1'} = -1 changes row 1' (to minus itself)", Simplify[CT[[2]] + gl["Cderived"][[2]]] === ConstantArray[0, 7] && CT[[2]] =!= gl["Cderived"][[2]]]];
Module[{saved = DownValues[piGap], rows},
 piGap[n_] := {idxTop[2], idxTop[0], idxTop[1]};          (* the gap-0 relabelling in every gap *)
 rows = Table[Module[{r = runString[l, 1]}, If[AssociationQ[r], Expand[Join[Table[(r["acc"] /. laurent)[levelOfCol[c]], {c, colOrder}], {0, 0}]], "err"]], {l, labels}];
 DownValues[piGap] = saved;
 ctrl["the A2 gap-0 relabelling used in every gap changes C (or breaks the transport)", rows =!= Table[Join[Take[Cmine[[b]], 5], {0, 0}], {b, 7}]]];
Module[{saved = DownValues[upA1], rows},
 upA1[L_, n_, g_] := {pr[g, betaA1[L]]/2 q^(2 n) pA1L, g};   (* no relabelling in odd gaps *)
 rows = Table[Module[{r = runString[l, 1]}, If[AssociationQ[r], Expand[Join[Table[(r["acc"] /. laurent)[levelOfCol[c]], {c, colOrder}], {0, 0}]], "err"]], {l, labels}];
 DownValues[upA1] = saved;
 ctrl["A1 passages without the odd-gap reflection change C", rows =!= Table[Join[Take[Cmine[[b]], 5], {0, 0}], {b, 7}]]];

Global`pkgPut[<|"note" -> "agent verify: independent re-implementation of the corner rules (formal local integrals kA1, kA1in, kA2, kA2in, pA1L = P0[T_L], pA2[i] = P0[T_i] (gap 0, bottom label i), kCp = K_C+, kCm = K_C-), per thimble: acc = coefficient sums per level (39, 40, 41, 42, 46, Cp, Cm), events, final root, eps from A = +A0.",
   "labels" -> labels, "eps" -> epsV, "acc" -> Association[Table[l -> res[l]["acc"], {l, labels}]], "events" -> Association[Table[l -> res[l]["events"], {l, labels}]],
   "gEnd" -> Association[Table[l -> res[l]["gEnd"], {l, labels}]], "Claurent" -> Cmine, "laurentRules" -> laurent|>, myDir <> "/data/v-rules.m"];
Print["  wrote data/v-rules.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
