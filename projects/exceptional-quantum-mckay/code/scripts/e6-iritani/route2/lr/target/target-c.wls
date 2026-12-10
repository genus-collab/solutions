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
(* target-c.wls (agent "target", item 3c, 29 Sep 2026): the large-t PATH GEOMETRY of the seven canonical thimbles (independent of h).
   Uses the fixed package route2/s2/fix3/fix3/e6classes-fix3.wl (E6CInit, E6CPolish, E6CStringSpec, E6CBendsAt, E6CTautVerts, E6CClearance, E6CPath) exactly
   as pt-thim.wls does.  At t = 10, 15, 20 (wall-Newton polished critical values, precision 60 / 100 / 140):
   G1  the seven critical values: level L_j (38..46), Re ell_j - L_j t, Im ell_j against (i) the J-branch phi_j = (1/2) Im <lambda_p, xi> of the column of the
       level (sigma_j = (Im ell_j - phi_j)/pi, expected an integer, odd for the negative model -1/4) and (ii) the limiting argument (N_j = (Im ell_j - arg_j)/2pi).
   G2  for each label b: the taut string eb -> bends -> far end: vertex list (obstacle j:n, level, side, q-exponent sigma_j + 2n), tautness (turn x side > 0,
       hairpin = pi) and clearance; the range of Re ell = log|Lambda| (which levels); the net winding around Lambda = 0, (Im ef - Im eb)/2pi; the end
       direction arg Lambda -> pi k0; for every edge and every level strictly inside its Re-range, the crossing height y and the lift interval
       (the edge passes between j:n and j:n+1), with the vertical margin and the normalised exponent (y - phi_j)/pi; the level-38 plateau: for every vertex
       at 4:n or 7:m, the partner (7 or 4) lift nearest to it and its side relative to the adjacent edges.
   G3  the limit t -> infinity from the limiting arguments and the levels: crossing heights y_inf = Im_A + (Im_B - Im_A)(L_c - L_A)/(L_B - L_A) (exact
       multiples of pi) and their lift intervals, compared with the observed ones.
   G4  stability: the combinatorial fingerprint (vertices, sides, crossing lift intervals, partner sides, exponents) is the same at t = 10, 15, 20.
   Controls: the string with the first bend flipped is not taut; a shifted lift labelling changes the fingerprint; a wrong limiting argument changes the
   predicted lift intervals; E6CPath's homotopy checks of the canonical path.
   Writes data/e6lr-geometry.m.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
f4[x_] := ToString[NumberForm[N[x], {8, 4}]];
scr = Global`pkgSP;
dir = scr <> "/route2/lr/target"; dataDir = dir <> "/data";
Print["target-c.wls  ", DateString[], "  ", $Version];
Global`pkgGet[scr <> "/route2/s2/fix3/fix3/e6classes-fix3.wl"];
E6CInit[];
Print["  E6CInit done", tm[]];
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"]; marks = "marks" /. gd;
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
labs = E6CLabels;                                                          (* j = 1..7: 2, 2'', 2', 1, 1', 1'', 3 *)
chk["E6CLabels = {2, 2'', 2', 1, 1', 1'', 3}", labs === {"2", "2''", "2'", "1", "1'", "1''", "3"}];
dd = {1, 1, 1, 2, 3, 4};
lamOf = {lamP[[5]], lamP[[1]], lamP[[3]], lamC, lamP[[4]], lamP[[2]], lamC};   (* the J-monomial of the level of j: p6, E1^E2, E4^E5, C, p5, p1, C *)
colOf = {"p6", "E1^E2", "E4^E5", "C", "p5", "p1", "C"};
lev = (lamOf[[#]] . dd)/2 & /@ Range[7];
chk["the levels (lambda . d)/2 of the columns are 42, 39, 40, 38, 46, 41, 38 for j = 1..7 (2, 2'', 2', 1, 1', 1'', 3)", lev === {42, 39, 40, 38, 46, 41, 38}];
phiJ = Table[-Pi (lamOf[[j]] . marks)/24, {j, 7}];                          (* (1/2) Im <lambda, xi>, <alpha_k, xi> = -2 pi i marks_k/24 *)
Print["  J-branches phi_j/pi: ", Thread[labs -> phiJ/Pi]];
sgnModel = {-1, -1, -1, 1, 1, 1, 1};                                       (* -1/4 for 2, 2'', 2'; 4/27 for 1', 1''; (1 -+ sqrt Q3)^2 -> 1 for 1, 3 *)
limArg = {-5 Pi/6, -5 Pi/6, -5 Pi/6, Pi/3, 0, 0, Pi/3};
chk["the limiting arguments of the brief are the arguments of (model sign) x J-branch: arg_j = phi_j + (pi if the model value is negative) mod 2 pi",
  AllTrue[Range[7], IntegerQ[(limArg[[#]] - phiJ[[#]] - If[sgnModel[[#]] < 0, Pi, 0])/(2 Pi)] &]];
k0 = Table[E6CInfo[l]["k0"], {l, labs}];
jOf = AssociationThread[labs -> Range[7]];
parseId[s_String] := ToExpression[StringSplit[s, ":"]];
idS[{j_, n_}] := ToString[j] <> ":" <> ToString[n];
tList = {10, 15, 20}; precOf[t_] := Which[t <= 10, 60, t <= 15, 100, True, 140];
labOrder = {"1", "1'", "1''", "3", "2", "2'", "2''"};                      (* the order of R's columns, for the output *)

(* ---- the analysis at one t, for given (machine) positions ells ---- *)
crossData[ells_, v_, jsA_] := Module[{out = {}},
   Do[Module[{A = v[[i]], B = v[[i + 1]], lo, hi, cr = {}},
      lo = Min[Re[A], Re[B]]; hi = Max[Re[A], Re[B]];
      Do[If[lo < Re[ells[[j]]] < hi && ! (MemberQ[{4, 7}, j] && MemberQ[{4, 7}, jsA[[i]]] && Abs[Re[ells[[j]]] - Re[A]] < 1) &&
          ! (MemberQ[{4, 7}, j] && i + 1 <= Length[jsA] && MemberQ[{4, 7}, jsA[[i + 1]]] && Abs[Re[ells[[j]]] - Re[B]] < 1),
         Module[{y = Im[A] + (Im[B] - Im[A]) (Re[ells[[j]]] - Re[A])/(Re[B] - Re[A]), f, nb},
          f = (y - Im[ells[[j]]])/(2 Pi); nb = Floor[f];
          AppendTo[cr, <|"j" -> j, "label" -> labs[[j]], "level" -> lev[[j]], "y" -> y, "nBelow" -> nb, "margin" -> 2 Pi Min[f - nb, nb + 1 - f], "expo" -> (y - phiJ[[j]])/Pi|>]]], {j, 7}];
      cr = SortBy[cr, If[Re[B] > Re[A], #["level"], -#["level"]] &];
      AppendTo[out, <|"edge" -> i, "dir" -> Sign[Re[B] - Re[A]], "cross" -> cr|>]], {i, Length[v] - 1}];
   out];
analyse[t_, ells_, lab_, bendsIn_: Automatic] := Module[{spec = E6CStringSpec[lab], bends, v, ids, js, cl, verts, partner, winding, edges, reR},
   bends = If[bendsIn === Automatic, E6CBendsAt[lab, t], bendsIn];
   v = E6CTautVerts[spec, bends, ells];
   ids = Join[{{spec["jo"], spec["nStart"]}}, parseId /@ bends[[All, 1]]];
   js = Append[ids[[All, 1]], 0];                                          (* 0 = the far end *)
   cl = E6CClearance[spec, bends, ells];
   verts = Table[With[{j = ids[[i, 1]], n = ids[[i, 2]]}, <|"id" -> idS[ids[[i]]], "label" -> labs[[j]], "level" -> lev[[j]], "side" -> If[i == 1, 0, bends[[i - 1, 2]]],
       "re" -> Re[v[[i]]], "im" -> Im[v[[i]]], "expo" -> (Im[v[[i]]] - phiJ[[j]])/Pi|>], {i, Length[ids]}];
   (* the level-38 plateau: partner lift nearest to each vertex at 4:n or 7:m, and its side (+1 = left) w.r.t. the incoming and outgoing edges *)
   partner = Table[With[{j = ids[[i, 1]]}, If[! MemberQ[{4, 7}, j], Nothing,
       Module[{jp = If[j == 4, 7, 4], m, P, dIn, dOut},
        m = Round[(Im[v[[i]]] - Im[ells[[jp]]])/(2 Pi)]; P = ells[[jp]] + 2 Pi I m;
        dIn = If[i == 1, None, Sign[Im[Conjugate[v[[i]] - v[[i - 1]]] (P - v[[i - 1]])]]];
        dOut = Sign[Im[Conjugate[v[[i + 1]] - v[[i]]] (P - v[[i]])]];
        <|"vertex" -> idS[ids[[i]]], "partner" -> idS[{jp, m}], "dist" -> Abs[P - v[[i]]], "argDelta/pi" -> Arg[P - v[[i]]]/Pi, "sideIn" -> dIn, "sideOut" -> dOut|>]]], {i, Length[ids]}];
   winding = (Im[Last[v]] - Im[First[v]])/(2 Pi);
   edges = crossData[ells, v, js];
   reR = {Min[Re[v]], Max[Re[v]]};
   <|"t" -> t, "label" -> lab, "k0" -> spec["kFar"], "bends" -> bends, "v" -> v, "verts" -> verts, "far" -> Last[v], "clear" -> cl["min"], "clearAt" -> cl["arg"],
     "turns" -> cl["turns"], "minTurn" -> cl["minTurn"], "partner" -> partner, "winding" -> winding, "edges" -> edges, "reRange" -> reR,
     "reRangeLevels" -> (reR - Re[ells[[4]]])/t + 38|>];
fingerprint[a_] := {a["bends"], Round[#["expo"]] & /@ a["verts"], {#["dir"], {#["j"], #["nBelow"]} & /@ #["cross"]} & /@ a["edges"],
   {#["vertex"], #["partner"], #["sideIn"], #["sideOut"]} & /@ a["partner"]};

(* ============================== G1 ============================== *)
results = <||>; jtab = <||>; paths = <||>;
Do[Module[{p = precOf[t], pol, ells},
   section["t = " <> ToString[t] <> ": polish of the seven critical values at precision " <> ToString[p]];
   pol = E6CPolish[t, p];
   chk["t = " <> ToString[t] <> ": the wall Newton polish converged for all seven critical values (lift deviation " <> e2[pol["dev"]] <> ")", TrueQ[pol["ok"]] && pol["dev"] < 10^-3];
   ells = SetPrecision[pol["ell"], MachinePrecision];
   jtab[t] = Table[<|"j" -> j, "label" -> labs[[j]], "level" -> lev[[j]], "col" -> colOf[[j]], "re" -> Re[ells[[j]]], "reMinusLt" -> Re[ells[[j]]] - lev[[j]] t,
       "im/pi" -> Im[ells[[j]]]/Pi, "sigma" -> (Im[ells[[j]]] - phiJ[[j]])/Pi, "N" -> (Im[ells[[j]]] - limArg[[j]])/(2 Pi)|>, {j, 7}];
   Print["  j  label  level  column   Re ell - L t      Im ell/pi       sigma = (Im ell - phi)/pi     N = (Im ell - arg_lim)/2pi"];
   Do[With[{r = jtab[t][[j]]}, Print["  ", j, "  ", r["label"], "  ", r["level"], "  ", r["col"], "   ", f4[r["reMinusLt"]], "   ", f4[r["im/pi"]], "   ", f4[r["sigma"]], "   ", f4[r["N"]]]], {j, 7}];
   Do[results[{t, lab}] = analyse[t, ells, lab], {lab, labOrder}];
   (* the path check of the production (E6CPath's homotopy checks), at this t *)
   Do[Module[{path = Quiet[E6CPath[lab, t, "Prec" -> p, "Polish" -> pol]]}, paths[{t, lab}] = If[AssociationQ[path], TrueQ[path["ok"]], False]], {lab, labOrder}];
   chk["t = " <> ToString[t] <> ": E6CPath's homotopy checks pass for all seven canonical paths (w-leg and polyline wind 0 around every non-bend obstacle)", AllTrue[labOrder, paths[{t, #}] &]];
   jtab[{t, "ells"}] = ells], {t, tList}];

section["G1  summary of the critical values"];
Module[{s20 = Round[#["sigma"]] & /@ jtab[20], N20 = Round[#["N"]] & /@ jtab[20]},
  Print["  sigma_j (rounded) at t = 20: ", Thread[labs -> s20], ";  N_j: ", Thread[labs -> N20]];
  chk["sigma_j and N_j are within 0.05 of integers at t = 10, 15, 20 and the same integers at the three times",
   AllTrue[tList, Function[t, Max[Abs[#["sigma"] - Round[#["sigma"]]] & /@ jtab[t]] < 1/20 && Max[Abs[#["N"] - Round[#["N"]]] & /@ jtab[t]] < 1/20 &&
      (Round[#["sigma"]] & /@ jtab[t]) === s20 && (Round[#["N"]] & /@ jtab[t]) === N20]]];
  Print["  deviations from the integers: sigma ", Table[t -> e2[Max[Abs[#["sigma"] - Round[#["sigma"]]] & /@ jtab[t]]], {t, tList}], ", N ", Table[t -> e2[Max[Abs[#["N"] - Round[#["N"]]] & /@ jtab[t]]], {t, tList}]];
  chk["sigma_j is odd exactly for the negative model (2, 2'', 2') and even for the others", And @@ Table[If[sgnModel[[j]] < 0, OddQ[s20[[j]]], EvenQ[s20[[j]]]], {j, 7}]];
  Print["  slopes (Re ell(20) - Re ell(10))/10: ", Table[labs[[j]] -> f4[(jtab[20][[j]]["re"] - jtab[10][[j]]["re"])/10], {j, 7}]];
  sigInt = s20; NInt = N20];

(* ============================== G2 ============================== *)
section["G2  the taut strings at t = 10, 15, 20"];
Do[Do[Module[{a = results[{t, lab}]},
    Print[""]; Print["  --- T[", lab, "] at t = ", t, " (k0 = ", a["k0"], "): bends ", a["bends"]];
    Print["    vertices (id, label, level, side, Re, Im/pi, q-exponent (Im - phi)/pi): "];
    Do[Print["      ", vx["id"], "  ", vx["label"], "  L", vx["level"], "  side ", vx["side"], "  Re ", f4[vx["re"]], "  Im/pi ", f4[vx["im"]/Pi], "  expo ", f4[vx["expo"]]], {vx, a["verts"]}];
    Print["      far end: Re ", f4[Re[a["far"]]], ", Im/pi ", f4[Im[a["far"]]/Pi], " (arg Lambda -> pi k0 at infinity)"];
    Print["    turns x side ", f4 /@ a["turns"], ", min ", f4[a["minTurn"]], ";  clearance ", e2[a["clear"]], " (", a["clearAt"], ")"];
    Print["    Re ell range ", f4 /@ a["reRange"], " = levels ", f4 /@ a["reRangeLevels"], " (Re - Re ell_1)/t + 38;  net winding around Lambda = 0: ", f4[a["winding"]], " turns"];
    Do[Print["    edge ", e["edge"], " (", If[e["dir"] > 0, "outward", "inward"], "): ",
       StringRiffle[Table["L" <> ToString[c["level"]] <> " [" <> c["label"] <> "] between " <> ToString[c["j"]] <> ":" <> ToString[c["nBelow"]] <> " and :" <> ToString[c["nBelow"] + 1] <>
          " (margin " <> f4[c["margin"]] <> ", (y - phi)/pi " <> f4[c["expo"]] <> ")", {c, e["cross"]}], "; "]], {e, a["edges"]}];
    Do[Print["    plateau: vertex ", pr["vertex"], ": partner ", pr["partner"], " at distance ", e2[pr["dist"]], ", arg/pi ", f4[pr["argDelta/pi"]], ", side w.r.t. incoming edge ", pr["sideIn"],
       ", outgoing edge ", pr["sideOut"]], {pr, a["partner"]}]], {lab, labOrder}], {t, tList}];
chk["every canonical string is taut at t = 10, 15, 20 (turn x side > 0 at every bend, the hairpin counted as pi) with positive clearance",
  AllTrue[Flatten[Table[{t, lab}, {t, tList}, {lab, labOrder}], 1], results[#]["minTurn"] > 0 && results[#]["clear"] > 0 &]];
Print["  smallest clearance per label and t: ", Table[lab -> Table[e2[results[{t, lab}]["clear"]], {t, tList}], {lab, labOrder}]];
ctrl["the string with the FIRST BEND FLIPPED is not taut (some turn x side < 0) for every label with bends, at t = 10, 15, 20",
  AllTrue[Flatten[Table[{t, lab}, {t, tList}, {lab, labOrder}], 1], Module[{b = E6CBendsAt[#[[2]], #[[1]]], a}, b[[1, 2]] = -b[[1, 2]];
     a = analyse[#[[1]], jtab[{#[[1]], "ells"}], #[[2]], b]; a["minTurn"] < 0] &]];

(* ============================== G3 ============================== *)
(* RUN 2 (logs/target-c-run2-g3fail.log) predicted the crossings from the levels and the limiting arguments alone and FAILED: (i) it assumed that every
   string's last bend is at level 46 (false for 1', 1'', 3, whose last bend is 4:1 at level 38, so their last edge crosses every level up to the far end);
   (ii) several limit crossings lie EXACTLY on a lift.  RUN 3: the far-end edge is included, and every crossing is classified: REGULAR (the limit lies
   strictly inside a lift interval), DEGENERATE AT ORDER 1/t (the limit is on a lift; the side is decided by the 1/t term, computed exactly from the
   asymptotic model positions ell_j ~ L_j t + log|c_j| + i Im_inf, |c| = 1/4, 1, 4/27, and the far-end rule), or DEGENERATE TO ALL ORDERS IN 1/t (only
   exponentially small terms decide: NOT predicted, the observed side is listed). *)
section["G3  the limit t -> infinity: crossing heights from the levels, the model constants and the limiting arguments"];
imInf[{j_, n_}] := limArg[[j]] + 2 Pi (NInt[[j]] + n);
cAbs = {1/4, 1/4, 1/4, 1, 4/27, 4/27, 1};
Print["  Re ell_j - L_j t - log|c_j| at t = 10, 15, 20: ", Table[t -> e2[Max[Table[Abs[jtab[t][[j]]["reMinusLt"] - Log[cAbs[[j]]]], {j, 7}]]], {t, tList}]];
chk["Re ell_j - L_j t -> log|c_j|, |c| = 1/4 (2, 2'', 2'), 1 (1, 3), 4/27 (1', 1''): within 1e-3 at t = 20 (observed; the model constants of the brief)",
  Max[Table[Abs[jtab[20][[j]]["reMinusLt"] - Log[cAbs[[j]]]], {j, 7}]] < 10^-3];
modelPred[lab_, argL_, cA_] := Module[{a = results[{20, lab}], ids, pts, reM, out = {}},
   reM[j_] := lev[[j]] tt + Log[cA[[j]]];
   ids = Join[{{E6CInfo[lab]["jo"], E6CStringSpec[lab]["nStart"]}}, parseId /@ a["bends"][[All, 1]]];
   pts = Append[Table[{reM[id[[1]]], argL[[id[[1]]]] + 2 Pi (NInt[[id[[1]]]] + id[[2]]), id[[1]]}, {id, ids}],
     {reM[5] + Log[50], Pi E6CStringSpec[lab]["kFar"], 0}];                (* the far end: log 50 + max_j Re ell_j, the max being the level-46 value (j = 5) *)
   Do[Module[{A = pts[[i]], B = pts[[i + 1]], cr = {}},
      Do[Module[{lo, hi, rj = reM[j] /. tt -> 1000, rA = A[[1]] /. tt -> 1000, rB = B[[1]] /. tt -> 1000},
         lo = Min[rA, rB]; hi = Max[rA, rB];
         If[lo < rj < hi && ! (MemberQ[{4, 7}, j] && (MemberQ[{4, 7}, A[[3]]] || MemberQ[{4, 7}, B[[3]]])),
          Module[{y, f, fI, nI, kap, type, pn},
           y = A[[2]] + (B[[2]] - A[[2]]) (reM[j] - A[[1]])/(B[[1]] - A[[1]]);
           f = (y - argL[[j]] - 2 Pi NInt[[j]])/(2 Pi);
           fI = Limit[f, tt -> Infinity]; nI = Floor[fI];
           Which[fI != nI, type = "regular"; kap = None; pn = nI,
            True, kap = Limit[tt (f - fI), tt -> Infinity];
            Which[kap < 0, type = "1/t"; pn = nI - 1, kap > 0, type = "1/t"; pn = nI, True,
             If[Simplify[f - fI] === 0, type = "all orders"; pn = None, kap = Limit[tt^2 (f - fI), tt -> Infinity]; type = "1/t^2"; pn = If[kap < 0, nI - 1, nI]]]];
           AppendTo[cr, <|"j" -> j, "n" -> pn, "type" -> type, "fInf" -> fI, "kappa" -> kap|>]]]], {j, 7}];
      cr = SortBy[cr, If[(B[[1]] /. tt -> 1000) > (A[[1]] /. tt -> 1000), lev[[#["j"]]], -lev[[#["j"]]]] &];
      AppendTo[out, cr]], {i, Length[pts] - 1}];
   out];
predAll = Association[Table[lab -> modelPred[lab, limArg, cAbs], {lab, labOrder}]];
Do[Print["  T[", lab, "] predicted per edge {j, n, type, fInf, kappa}: ", Map[{#["j"], #["n"], #["type"], #["fInf"], If[#["kappa"] === None, "-", N[#["kappa"], 4]]} &, predAll[lab], {2}]], {lab, labOrder}];
obsCross[t_, lab_] := (DeleteCases[{#["j"], #["nBelow"]} & /@ #["cross"], {4 | 7, _}]) & /@ results[{t, lab}]["edges"];
predCross[pr_] := Map[{#["j"], #["n"]} &, pr, {2}];
Do[Print["  T[", lab, "] observed {j, nBelow} per edge at t = 10, 15, 20: ", Table[obsCross[t, lab], {t, tList}]], {lab, labOrder}];
degList = Flatten[Table[Select[Flatten[predAll[lab], 1], #["type"] =!= "regular" &] /. a_Association :> Append[a, "label" -> lab], {lab, labOrder}], 1];
Print["  degenerate crossings (label, level j, type, kappa): ", {#["label"], #["j"], #["type"], If[#["kappa"] === None, "-", N[#["kappa"], 5]]} & /@ degList];
Print["  counts: regular ", Count[Flatten[Table[Flatten[predAll[lab], 1], {lab, labOrder}], 1], _?(#["type"] === "regular" &)], ", degenerate at order 1/t ",
  Count[degList, _?(#["type"] === "1/t" &)], ", 1/t^2 ", Count[degList, _?(#["type"] === "1/t^2" &)], ", to all orders in 1/t ", Count[degList, _?(#["type"] === "all orders" &)]];
matchQ[t_, lab_] := Module[{o = obsCross[t, lab], p = predCross[predAll[lab]]},
   Length[o] == Length[p] && And @@ Table[Length[o[[e]]] == Length[p[[e]]] && And @@ Table[p[[e, c]] === o[[e, c]] || p[[e, c, 2]] === None && p[[e, c, 1]] == o[[e, c, 1]], {c, Length[o[[e]]]}], {e, Length[o]}]];
chk["every level crossing that is regular or degenerate at a finite order in 1/t has, at t = 10, 15, 20, exactly the predicted lift interval (all seven strings, far-end edges included; the plateau pair 4/7 treated below)",
  AllTrue[Flatten[Table[{t, lab}, {t, tList}, {lab, labOrder}], 1], matchQ @@ # &]];
Module[{allO = Select[degList, #["type"] === "all orders" &]},
  Do[Module[{lab = d["label"], rows},
     rows = Table[Module[{hits = Select[Flatten[results[{t, lab}]["edges"][[All, "cross"]], 1], #["j"] == d["j"] &]}, {t, {#["nBelow"], e2[#["margin"]]} & /@ hits}], {t, tList}];
     Print["  NOT PREDICTED (degenerate to all orders in 1/t): T[", lab, "], level ", lev[[d["j"]]], " (j = ", d["j"], ", label ", labs[[d["j"]]], "), limit on the lift ", d["j"], ":", d["fInf"],
      ";  observed {t, {nBelow, margin}}: ", rows]], {d, allO}]];
(* the level-38 plateau: the partner of 4:n is 7:(n-3) in the direction arg(ell_7 - ell_4) = -7 pi/8 (from u_3/u_1 ~ ((1 - e^{-x_3/2})/(1 + e^{-x_3/2}))^2, x_3 = t - i pi/4:
   ell_7 - ell_4 ~ -4 e^{-t/2} e^{i pi/8}), and Im ell_7 - Im ell_4 -> 6 pi (N_7 - N_4 = 3); predicted side of the partner w.r.t. the adjacent edges (their asymptotic
   directions are horizontal: inward = -1, outward = +1): sign Im(conj(direction) e^{i theta}) *)
Module[{pred, obs, ok = True, dirP},
  dirP[v_] := If[StringStartsQ[v, "4:"], -7 Pi/8, Pi/8];
  Do[Do[Module[{a = results[{t, lab}], vIdx},
      Do[Module[{i = First[First[Position[a["verts"][[All, "id"]], pr["vertex"]]]], dIn, dOut, sIn, sOut, jn = parseId[pr["vertex"]], pp = parseId[pr["partner"]]},
         dIn = If[i == 1, None, Sign[a["verts"][[i]]["re"] - a["verts"][[i - 1]]["re"]]];
         dOut = Sign[If[i + 1 <= Length[a["verts"]], a["verts"][[i + 1]]["re"], Re[a["far"]]] - a["verts"][[i]]["re"]];
         sIn = If[dIn === None, None, Sign[Sin[dirP[pr["vertex"]] - If[dIn > 0, 0, Pi]]]]; sOut = Sign[Sin[dirP[pr["vertex"]] - If[dOut > 0, 0, Pi]]];
         If[! (sIn === pr["sideIn"] && sOut === pr["sideOut"] && pp[[2]] == jn[[2]] + If[jn[[1]] == 4, -3, 3] && Abs[pr["argDelta/pi"] - dirP[pr["vertex"]]/Pi] < 10^-2), ok = False;
          Print["  plateau mismatch: T[", lab, "] t = ", t, " ", pr]]], {pr, a["partner"]}]], {lab, labOrder}], {t, tList}];
  Print["  plateau: ", Total[Table[Length[results[{t, lab}]["partner"]], {t, tList}, {lab, labOrder}], 2], " vertex/partner pairs at t = 10, 15, 20; partner distances at t = 20: ",
   Union[Flatten[Table[e2[#["dist"]] & /@ results[{20, lab}]["partner"], {lab, labOrder}]]], " (4 e^{-10} = ", e2[4 Exp[-10.]], ")"];
  chk["level-38 plateau: at every vertex 4:n (7:m) of every string the partner is 7:(n-3) (4:(m+3)) in the direction -7 pi/8 (pi/8), and its side w.r.t. the adjacent edges is the one this direction gives (the string turns around 4:n only, never around the pair)", ok]];
ctrl["with a wrong limiting argument for the C level (pi/3 -> -pi/3) the predicted lift intervals differ from the observed ones for some string",
  AnyTrue[labOrder, predCross[modelPred[#, ReplacePart[limArg, {4 -> -Pi/3, 7 -> -Pi/3}], cAbs]] =!= predCross[predAll[#]] &]];
(* RUN 3 had here the control "model constants of p5 and p6 exchanged": NOT detected, and it could not be: at the level-42 crossings of the C-p5 edges the
   1/t term is (Im_p5end - Im_Cend) delta/(8 t) with delta = log|c_p6| - (log|c_C| + log|c_p5|)/2, and the exchange leaves delta negative
   (log(4/27) - log(1/4)/2 = -1.22 against the true log(1/4) - log(4/27)/2 = -0.43).  Replaced by a control that changes the sign of delta: *)
Print["  delta = log|c_p6| - (log|c_C| + log|c_p5|)/2 = log(1/4) - log(4/27)/2 = ", N[Log[1/4] - Log[4/27]/2, 6], " (the sign that resolves the level-42 degenerate crossings)"];
ctrl["with |c_p6| = 1/2 in place of 1/4 (delta = log(1/2) - log(4/27)/2 > 0) the 1/t resolution of the level-42 degenerate crossings flips and the predictions differ from the observed intervals",
  AnyTrue[labOrder, predCross[modelPred[#, limArg, ReplacePart[cAbs, {1 -> 1/2}]]] =!= predCross[predAll[#]] &]];

(* ============================== G4 ============================== *)
section["G4  stability of the combinatorial data at t = 10, 15, 20"];
fp = Association[Table[{t, lab} -> fingerprint[results[{t, lab}]], {t, tList}, {lab, labOrder}]];
Do[Print["  T[", lab, "]: fingerprints equal at 10, 15, 20: ", fp[{10, lab}] === fp[{15, lab}] === fp[{20, lab}]], {lab, labOrder}];
chk["the combinatorial data (bends and sides, vertex exponents, crossing lift intervals, plateau partner sides) are IDENTICAL at t = 10, 15, 20 for all seven strings",
  AllTrue[labOrder, fp[{10, #}] === fp[{15, #}] === fp[{20, #}] &]];
ctrl["a mislabelled lift (ell of label 2 shifted by 2 pi i) changes the fingerprint of some string at t = 20",
  AnyTrue[labOrder, Module[{e = jtab[{20, "ells"}]}, e[[1]] += 2 Pi I; fingerprint[analyse[20, e, #]] =!= fp[{20, #}]] &]];
Print["  net windings (turns) at t = 10, 15, 20: ", Table[lab -> Table[f4[results[{t, lab}]["winding"]], {t, tList}], {lab, labOrder}]];
Module[{wInf = Table[lab -> (Pi E6CStringSpec[lab]["kFar"] - imInf[{E6CInfo[lab]["jo"], E6CStringSpec[lab]["nStart"]}])/(2 Pi), {lab, labOrder}]},
  Print["  limiting windings (pi k0 - Im_inf(start))/2pi: ", wInf];
  chk["the net windings converge to the limiting values (pi k0 - Im_inf(start))/2pi (deviation at t = 20 below 0.01, decreasing from t = 10)",
   AllTrue[wInf, Abs[results[{20, #[[1]]}]["winding"] - #[[2]]] < 1/100 && Abs[results[{20, #[[1]]}]["winding"] - #[[2]]] <= Abs[results[{10, #[[1]]}]["winding"] - #[[2]]] &]]];

Global`pkgPut[<|"note" -> "large-t geometry of the canonical thimble strings (e6classes-fix3.wl, wall-Newton polished critical values); ell = log Lambda; obstacle j:n = ell_j + 2 pi i n, j = 1..7 = labels 2, 2'', 2', 1, 1', 1'', 3; side +1 = obstacle to the LEFT of the directed string; expo = (Im - phi_j)/pi with phi_j = (1/2) Im <lambda_p, xi> the J-branch of the column of the level; crossing nBelow = n such that the edge passes between j:n and j:n+1",
   "labs" -> labs, "levels" -> lev, "columns" -> colOf, "phi" -> phiJ, "limArg" -> limArg, "sigma" -> sigInt, "N" -> NInt, "jtab" -> KeyTake[jtab, tList],
   "strings" -> Association[Table[{t, lab} -> KeyDrop[results[{t, lab}], {"v"}], {t, tList}, {lab, labOrder}]], "predicted" -> predAll, "fingerprints" -> fp, "pathOK" -> paths|>,
  dataDir <> "/e6lr-geometry.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
