(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-coll.wls : phase D' of the E8 case -- the first-order structure at the collisions, exact algebra only.
   Reads curveE8-op.m, e8-group-data.m and e8lg-op.m.

   Framework (condition (S) holds, so the nine canonical coordinates are analytic in tau with distinct slopes): the
   deformation P0 + tau P1 + ... must keep coincident sheets separate at first order.  Consequences, all testable:
     (a) on a doubled component F (P0 = F^2 G): F divides P1 = d_c P for every direction c; then the SUM of the
         first-order insertions of the two branches on it is  a1 + a2 = -2 (d_Lambda P1)/(d_Lambda^2 P0)  on the sheet
         (from (t - f - tau a1)(t - f - tau a2) kappa^2 G, kappa = d_Lambda F), at a critical point as a limit;
     (b) on a simple sheet the insertion is  a = -P1/(d_Lambda P0)  on the sheet; at a node both vanish (the sheets are
         tangent there, both being critical), and the branch is the limit of the leading Taylor coefficients;
     (c) if the numerator vanishes to lower order than the denominator the insertion has a pole: the sheet does not
         deform analytically there (the E7 situation at a vertical line).
   Every sheet is explicit, Lambda = s (mu^k + mu^-k) (mu = nu^2 on the double cover), so restrictions are Laurent
   polynomials with integer coefficients, and all limits are ratios of exact Taylor coefficients at mu0 = w^j in
   Q(zeta_120).  Matching without inversion: branch alpha iff 2 H + w^(alpha)_c Lambda0 D = 0 in every direction c
   (simple sheet), pair {alpha, beta} iff 4 H1 + (w^(alpha) + w^(beta))_c Lambda0 D2 = 0 (doubled sheet).
   PASS/FAIL; exit code 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
cd = Get[dataDir <> "/curveE8-op.m"]; gd = Get[dataDir <> "/e8-group-data.m"]; od = Get[dataDir <> "/e8lg-op.m"];
{d, Pe, dPe, dPeVars} = {"d", "Pe", "dPe", "dPeVars"} /. cd;
{LW, wch, cyc, classNames, irrNames} = {"LW", "wch", "cyclotomic", "classNames", "irrNames"} /. gd;
{compData, sheets, critTable, vert} = {"compData", "sheets", "critTable", "vertical"} /. od;
r = 9; MMAX = 14; TLIMIT = 180;
redW[e_] := Expand[PolynomialRemainder[Expand[e], cyc, w]];
zeroQ[e_] := redW[e] === 0;
toC[e_] := e /. w -> Exp[2 Pi I/120];
wtab = Table[redW[w^p], {p, 0, 119}];
PLam = Sum[(-Lam)^e Pe[[e + 1]], {e, 0, d}];
dPu = Table[0, {8}];
Do[dPu[[dPeVars[[ii]]]] = Sum[(-Lam)^e dPe[[ii, e + 1]], {e, 0, d}], {ii, 7}];
dPu[[3]] = -D[PLam, Lam];
D1P = D[PLam, Lam]; D2P = D[PLam, {Lam, 2}];
wtw = Table[wch[[a, 2 ;; 9]], {a, r}];
pairSums = Flatten[Table[{{a, b}, redW /@ (wtw[[a]] + wtw[[b]])}, {a, r}, {b, a + 1, r}], 1];
Print["data loaded: ", Length[sheets], " sheets, ", Length[critTable], " critical points   [", tm[], " s]"];

(* Laurent polynomial -> {exponents, coefficients}: multiply by x^N first (CoefficientRules ignores negative powers) *)
toLP[expr_, N_] := Module[{rl = CoefficientRules[Expand[x^N expr], x]},
  If[rl === {}, {{}, {}},
   If[! FreeQ[rl[[All, 2]], x], Print["FAIL  toLP: a coefficient still contains x (shift N = ", N, " too small)"]; nFail++];
   {rl[[All, 1, 1]] - N, rl[[All, 2]]}]];
evalAt[{ns_, cs_}, j0_] := If[ns === {}, 0, Module[{grp = Total /@ GroupBy[Transpose[{Mod[j0 ns, 120], cs}], First -> Last]}, redW[Sum[grp[p] wtab[[p + 1]], {p, Keys[grp]}]]]];
taylorAt[{ns_, cs_}, j0_, m_] := If[ns === {}, 0, evalAt[{ns - m, cs Binomial[ns, m]}, j0]];
firstNZ[list_] := Module[{p = Position[list, Except[0], {1}, Heads -> False]}, If[p === {}, Infinity, p[[1, 1]] - 1]];
sheetSub[expr_, k_, s_] := With[{q = If[IntegerQ[k], 1, 2]}, Expand[expr /. {mu -> x^q, Lam -> s (x^(q k) + x^(-q k))}]];

sheetInfo = Table[Module[{ci = sh[[1]], k = sh[[2]], s = sh[[3]], q, S0, D1, D2, Hu, Hu1, mult},
    q = If[IntegerQ[k], 1, 2]; mult = "mult" /. compData[[ci]];
    S0 = sheetSub[PLam, k, s];
    NS = 10 q k;                                                        (* exponent shift: the most negative power is -q k d *)
    D1 = toLP[sheetSub[D1P, k, s], NS]; D2 = toLP[sheetSub[D2P, k, s], NS];
    Hu = Table[toLP[sheetSub[dPu[[i]], k, s], NS], {i, 8}];
    Hu1 = Table[toLP[sheetSub[D[dPu[[i]], Lam], k, s], NS], {i, 8}];
    Print["  sheet ", sh, " (q = ", q, ", multiplicity ", mult, "): P0 restricted = ", If[S0 === 0, "0", "NONZERO"], ";  d_u_i P restricted identically zero for i = ", Select[Range[8], Hu[[#, 1]] === {} &], ";  terms in D1, D2: ", {Length[D1[[1]]], Length[D2[[1]]]}, "   [", tm[], " s]"];
    <|"sheet" -> sh, "q" -> q, "mult" -> mult, "S0" -> S0, "D1" -> D1, "D2" -> D2, "Hu" -> Hu, "Hu1" -> Hu1|>], {sh, sheets}];
check["P0 restricted to every sheet vanishes identically (each sheet is a component of the curve)", And @@ (#["S0"] === 0 & /@ sheetInfo)];
dblSheets = Select[sheetInfo, #["mult"] >= 2 &];
check["on the two doubled components (k = 10, 15) every d_u_i P (i = 1..8) vanishes identically on the sheet: F divides P1 in every direction (the framework prediction)",
  And @@ Table[And @@ Table[si["Hu"][[i, 1]] === {}, {i, 8}], {si, dblSheets}]];
check["on the simple sheets (k = 5, 6, 30, 15/2) some d_u_i P does not vanish identically (non-vacuity of the previous check)",
  And @@ Table[Or @@ Table[si["Hu"][[i, 1]] =!= {}, {i, 8}], {si, Select[sheetInfo, #["mult"] == 1 &]}]];

res = {};
Do[Module[{c = ct, sh, si, k, s, q, j, j0, L0, mult, Dlp, Hlp, tD, tHu, tH, ordD, ordH, mTop, Dlead, Hlead, fac, match, status, roC, kind, ok},
   sh = "sheet" /. c; k = sh[[2]]; s = sh[[3]]; j = "j" /. c; L0 = "L0" /. c; kind = "kind" /. c;
   si = First[Select[sheetInfo, #["sheet"] === sh &]]; q = si["q"]; mult = si["mult"];
   j0 = If[q == 1, j, j/2];
   Print["    point ", Length[res] + 1, "/", Length[critTable], ": sheet ", sh, " j=", j, " ", kind, "   [", tm[], " s]"];
   Dlp = If[mult == 1, si["D1"], si["D2"]]; Hlp = If[mult == 1, si["Hu"], si["Hu1"]];
   status = "TIMEOUT"; roC = "-"; ordD = "?"; ordH = "?"; match = {};
   ok = TimeConstrained[
     tD = Module[{lst = {}, m = 0, v}, While[m <= MMAX, v = taylorAt[Dlp, j0, m]; AppendTo[lst, v]; If[v =!= 0, Break[]]; m++]; lst];
     ordD = firstNZ[tD]; mTop = If[ordD === Infinity, MMAX, ordD];
     tHu = Table[Table[taylorAt[Hlp[[i]], j0, m], {m, 0, mTop}], {i, 8}];
     tH = Table[redW /@ Sum[LW[[i, cc]] tHu[[i]], {i, 8}], {cc, 8}];
     ordH = firstNZ /@ tH;
     Which[
      ordD === Infinity, status = "DENOMINATOR ORDER > " <> ToString[MMAX],
      Min[ordH] < ordD, status = "POLE",
      True,
       Dlead = tD[[ordD + 1]]; Hlead = Table[If[ordH[[cc]] > ordD, 0, tH[[cc, ordD + 1]]], {cc, 8}];
       fac = If[mult == 1, 2, 4];
       If[mult == 1,
        match = Select[Range[r], And @@ Table[zeroQ[fac Hlead[[cc]] + wtw[[#, cc]] L0 Dlead], {cc, 8}] &];
        status = If[match === {}, "no single branch", irrNames[[match[[1]]]]],
        match = Select[pairSums, And @@ Table[zeroQ[fac Hlead[[cc]] + #[[2, cc]] L0 Dlead], {cc, 8}] &];
        status = If[match === {}, "no branch pair", "pair " <> irrNames[[match[[1, 1, 1]]]] <> "+" <> irrNames[[match[[1, 1, 2]]]]]];
       roC = Table[Chop[N[-fac toC[Hlead[[cc]]]/(toC[Dlead] toC[L0]), 20], 10^-15], {cc, 8}]];
     True, TLIMIT, False];
   If[! TrueQ[ok], Print["      TIMEOUT after ", TLIMIT, " s at this point"]];
   AppendTo[res, <|"sheet" -> sh, "k" -> k, "s" -> s, "j" -> j, "L0" -> L0, "kind" -> kind, "through" -> ("through" /. c), "vertical" -> ("vertical" /. c), "status" -> status, "readoff" -> roC, "ordDen" -> ordD, "ordNum" -> ordH|>]],
  {ct, critTable}];
Print["[", tm[], " s] all ", Length[res], " critical points analysed"];
Print["  table: sheet (k, s), j, Lambda0, kind, orders {denominator, numerator per direction}, result, numeric read-off"];
Do[With[{c = res[[i]]}, Print["    k=", c["k"], " s=", c["s"], " j=", c["j"], " L0=", istr[c["L0"]], "  ", c["kind"], If[c["vertical"], " (on a vertical line)", ""], "  orders ", istr[{c["ordDen"], c["ordNum"]}], "  -> ", c["status"], "  ", istr[c["readoff"]]]], {i, Length[res]}];
poles = Select[res, #["status"] === "POLE" &];
unmatched = Select[res, #["status"] === "no single branch" || #["status"] === "no branch pair" &];
timeouts = Select[res, #["status"] === "TIMEOUT" || StringMatchQ[#["status"], "DENOMINATOR*"] &];
Print["  poles: ", Length[poles], " (kinds ", Tally[poles[[All, "kind"]]], "; of them on vertical lines: ", Count[poles[[All, "vertical"]], True], ")"];
Print["  unmatched read-offs: ", Length[unmatched], ";  timeouts or undetermined orders: ", Length[timeouts]];
check["no point timed out and no denominator vanished beyond order " <> ToString[MMAX], timeouts === {}];
check["every critical point off the vertical lines has a finite first-order limit (no pole): the sheets separate at first order there, as the framework requires",
  And @@ Table[c["status"] =!= "POLE", {c, Select[res, ! #["vertical"] &]}]];
check["every finite read-off is exactly one central character (simple sheet) or exactly one pair sum (doubled sheet)", unmatched === {}];
check["the simple points reproduce the Phase D read-offs: branches 2 and 2' on C_30 at Lambda0 = -2", Sort[DeleteDuplicates[Select[res, #["kind"] === "simple" &][[All, "status"]]]] === {"2", "2'"}];
branchAt[st_] := Which[StringMatchQ[st, "pair *"], StringSplit[StringDrop[st, 5], "+"], MemberQ[irrNames, st], {st}, True, {}];
bmap = Table[{nm, Select[res, MemberQ[branchAt[#["status"]], nm] &]}, {nm, irrNames}];
Print["  branch map (branch: number of critical points carrying it, by kind; the points as {k, s, j, Lambda0, kind, status}):"];
Do[With[{nm = b[[1]], pts = b[[2]]}, Print["    ", nm, ": ", Length[pts], " points; kinds ", Tally[pts[[All, "kind"]]]];
   Do[Print["        ", istr[{p["k"], p["s"], p["j"], p["L0"], p["kind"], p["status"]}], "  through ", istr[p["through"]]], {p, pts}]], {b, bmap}];
covered = Select[bmap, Length[#[[2]]] > 0 &][[All, 1]];
Print["  branches located at some critical point with a finite limit: ", covered, ";  not located: ", Complement[irrNames, covered]];
Put[{"res" -> Normal /@ res, "branchMap" -> Table[{b[[1]], Normal /@ b[[2]]}, {b, bmap}],
     "note" -> "first-order structure at the 162 critical points; status = branch (simple sheet), pair a+b (doubled sheet: only the sum of the two insertions is first-order data), POLE (numerator of lower order than denominator); ordDen/ordNum = vanishing orders at mu0 of the denominator and of the numerators per direction -1,[4],[3],[6],[5],[5'],[10],[10']; readoff = numeric 2a/Lambda0 or 2(a1+a2)/Lambda0"}, outDir <> "/e8lg-coll.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
