(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-dbl.wls : the first-order splitting of the doubled components C10 and C15 of the E8 curve, globally and exactly.
   On a doubled component F = 0 (F = 1 - Lambda mu^10 + mu^20, sheet Lambda = mu^10 + mu^-10; F = 1 + Lambda mu^15 + mu^30,
   sheet Lambda = -(mu^15 + mu^-15)) one has P0 = F^2 Rt and P1 = F P1' (F | P1, Phase D').  Along u = cfpt + s LW.d,
   writing F = s m on the deformed curve gives m^2 Rt + m P1' + P2 = 0 on the sheet, so the two split sheets move by
        g_+- = (-P1' +- sqrt(D)) / (2 Rt d_Lambda F),   D := P1'^2 - 4 Rt P2   (all restricted to the sheet),
   with P1' linear and P2 quadratic in the eight sector coordinates d.  Questions answered here, exactly:
   (i) is D = S^2 a perfect square (S = sqrt(q) times a Laurent polynomial over Q, q a squarefree integer), i.e. are the
   split sheets rational at first order, Galois-conjugate over Q(sqrt q)?  (ii) are g_+- Laurent polynomials, with the
   E6-type monomial structure?  (iii) the read-offs g_+-(mu0) 2/Lambda0: at mu = 1 they must be w^(3), w^(3') on C10 and
   w^(2), w^(2') on C15; at the doubled-tangency points C15^2 + C30 (Lambda0 = 2) one sheet must give w^(4') (the line of
   the inner model) and the other the C30 read-off there (the conic).  Reads e8-group-data.m, curveE8-op.m, e8-prep.m,
   e8lg-ins.m, e8lg-f2-100000000.m.  Writes e8lg-dbl.m.  PASS/FAIL, controls, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; pr = Get[dataDir <> "/e8-prep.m"];
insd = Get[dataDir <> "/e8lg-ins.m"]; cs = Get[dataDir <> "/e8lg-f2-100000000.m"];
{LW, wch, cyc, irrNames} = {"LW", "wch", "cyclotomic", "irrNames"} /. gd;
{Pe0, d} = {"Pe", "d"} /. cd0; {D1, H2} = {"D1", "H2"} /. pr; insertions = "insertions" /. insd; content = "content" /. cs;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
atW[poly_, j_] := redW[Expand[poly /. mu -> w^j] /. w^m_ :> w^Mod[m, 120]];
sqrt5 = w^24 - w^48 - w^72 + w^96;
check["sqrt5 = zeta5 - zeta5^2 - zeta5^3 + zeta5^4 squares to 5 in Q(zeta_120)", redW[sqrt5^2 - 5] === 0];
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
D1get[i_] := If[i == 3, -D[PLam0, Lam], Select[D1, #[[1]] == i &][[1, 2]]];
H2get[i_, j_] := Module[{s = Sort[{i, j}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 2, D[PLam0, {Lam, 2}], n3 == 1, -D[D1get[o[[1]]], Lam], True, Select[H2, #[[1]] == s[[1]] && #[[2]] == s[[2]] &][[1, 3]]]];
dcP = Table[Expand[Sum[LW[[i, c]] D1get[i], {i, 8}]], {c, 8}];                                   (* d_{tau_c} P *)
Print["[", tm[], " s] first derivatives assembled"];
P2cc = Table[Expand[(1/2) Sum[LW[[i, c]] LW[[j, cc]] H2get[i, j], {i, 8}, {j, 8}]], {c, 8}, {cc, 8}];   (* P2 = sum_{c,c'} d_c d_c' P2cc *)
Print["[", tm[], " s] second-order forms assembled"];
wrow[a_] := wch[[a, 2 ;; 9]]; idx[nm_] := Position[irrNames, nm][[1, 1]];
(* Laurent-polynomial helpers *)
lpDiv[num_, den_] := Module[{N0, nP, dP, q, r},                                   (* exact quotient of Laurent polynomials in mu, or $Failed *)
   N0 = -Min[0, Exponent[num, mu, Min], Exponent[den, mu, Min]] + 2;
   nP = Expand[mu^(N0 + 400) num]; dP = Expand[mu^N0 den];
   q = PolynomialQuotient[nP, dP, mu]; r = PolynomialRemainder[nP, dP, mu];
   If[r === 0, Expand[q mu^-400], $Failed]];
comps ={{"C10", 10, 1 - Lam mu^10 + mu^20, mu^10 + mu^-10, -mu^10, 2, {"3", "3'"}},
   {"C15", 15, 1 + Lam mu^15 + mu^30, -(mu^15 + mu^-15), mu^15, -2, {"2", "2'"}}};
out = {};
Do[Module[{nm = cp[[1]], k = cp[[2]], F = cp[[3]], sheet = cp[[4]], dLF = cp[[5]], L0at1 = cp[[6]], pairAt1 = cp[[7]],
    Rt, P1p, sub, Rs, P1s, P2s, DD, c0, fl, q, T, S, gp, gm, polesP, polesM, ro1, okRO1, dtPts, okDT, expsP, expsM},
   Print["== ", nm, " ==   [", tm[], " s]"];
   Rt = PolynomialQuotient[PLam0, F^2, Lam];
   check[nm <> ": F^2 divides P0 exactly", PolynomialRemainder[PLam0, F^2, Lam] === 0];
   P1p = Table[PolynomialQuotient[dcP[[c]], F, Lam], {c, 8}];
   check[nm <> ": F divides d_c P exactly in all eight sectors (F | P1)", And @@ Table[PolynomialRemainder[dcP[[c]], F, Lam] === 0, {c, 8}]];
   sub[expr_] := Expand[expr /. Lam -> sheet];
   Rs = sub[Rt]; P1s = sub /@ P1p; P2s = Table[sub[P2cc[[c, cc]]], {c, 8}, {cc, 8}];
   DD = Table[Expand[P1s[[c]] P1s[[cc]] - 4 Rs P2s[[c, cc]]], {c, 8}, {cc, 8}];
   Print["  [", tm[], " s] discriminant forms computed; exponent ranges of D_cc: ", Table[If[DD[[c, c]] === 0, "0", {Exponent[DD[[c, c]], mu, Min], Exponent[DD[[c, c]], mu]}], {c, 8}]];
   (* rank one? *)
   check[nm <> ": the discriminant matrix D_{cc'} has rank one over the Laurent polynomials (all 2x2 minors vanish)",
     And @@ Flatten[Table[Expand[DD[[a, b]] DD[[e, f]] - DD[[a, f]] DD[[e, b]]] === 0, {a, 8}, {b, a, 8}, {e, a, 8}, {f, e, 8}]]];
   c0 = First[Select[Range[8], DD[[#, #]] =!= 0 &]];
   fl = FactorList[Expand[mu^(-Exponent[DD[[c0, c0]], mu, Min]) DD[[c0, c0]]]];
   q = 1; T = 1;
   Do[Module[{b = fa[[1]], e = fa[[2]]}, If[NumberQ[b], q *= b^e, If[EvenQ[e], T *= b^(e/2), q *= b^e]]], {fa, fl}];
   (* now D_{c0 c0} = q T^2 mu^{min}; q collects the constant and any odd-multiplicity factor; a perfect square iff q is a constant *)
   check[nm <> ": D_{c0 c0} (c0 = " <> ToString[c0] <> ") is a constant times the square of a polynomial (the odd-multiplicity part is a constant)", NumberQ[q]];
   Print["  the constant q = ", q, " (squarefree part ", If[NumberQ[q], Module[{n = Abs[Numerator[q]] Abs[Denominator[q]], sf = 1}, Do[If[OddQ[fe[[2]]], sf *= fe[[1]]], {fe, FactorInteger[n]}]; sf Sign[q]], "-"], ");  deg T = ", Exponent[T, mu]];
   If[NumberQ[q],
    Module[{sf, sq, qs, mn = Exponent[DD[[c0, c0]], mu, Min]},
     sf = Module[{n = Abs[Numerator[q]] Abs[Denominator[q]], s2 = 1}, Do[If[OddQ[fe[[2]]], s2 *= fe[[1]]], {fe, FactorInteger[n]}]; s2 Sign[q]];
     sq = Sqrt[q/sf];                                                              (* rational *)
     check[nm <> ": the squarefree part of q is 5 or 1 (the split sheets are conjugate over Q(sqrt 5) or rational)", MemberQ[{1, 5}, sf]];
     qs = If[sf == 5, sqrt5, 1];
     (* S_{c0} = sqrt(q) T mu^{mn/2}: mn must be even *)
     check[nm <> ": the minimal exponent of D_{c0 c0} is even", EvenQ[mn]];
     S = Table[0, {8}]; S[[c0]] = Expand[sq qs T mu^(mn/2)];
     Do[If[c != c0, S[[c]] = Module[{qq = lpDiv[DD[[c, c0]], Expand[sq T mu^(mn/2)]]}, If[qq === $Failed, $Failed, Expand[qq/sf qs]]]], {c, 8}];
     check[nm <> ": S_c = D_{c c0}/S_{c0} are Laurent polynomials for all sectors", And @@ (# =!= $Failed & /@ S)];
     check[nm <> ": D_{cc'} = S_c S_c' for all pairs (D is the square of S = sum_c d_c S_c, S_c in sqrt(q) Q[mu, mu^-1])",
       And @@ Flatten[Table[redW[Expand[DD[[a, b]] - S[[a]] S[[b]]]] === 0, {a, 8}, {b, a, 8}]]];
     (* the split-sheet insertions g_+- = (-P1' +- S)/(2 Rt dLF) on the sheet *)
     gp = Table[lpDiv[Expand[-P1s[[c]] + S[[c]]], Expand[2 Rs dLF]], {c, 8}];
     gm = Table[lpDiv[Expand[-P1s[[c]] - S[[c]]], Expand[2 Rs dLF]], {c, 8}];
     check[nm <> ": both split-sheet insertions g_+- are Laurent polynomials in all sectors (exact division by 2 Rt d_Lambda F on the sheet)",
       And @@ (# =!= $Failed & /@ Join[gp, gm])];
     If[And @@ (# =!= $Failed & /@ Join[gp, gm]),
      expsP = Table[If[gp[[c]] === 0, {}, Exponent[gp[[c]], mu, List]], {c, 8}]; expsM = Table[If[gm[[c]] === 0, {}, Exponent[gm[[c]], mu, List]], {c, 8}];
      Print["  g_+ exponents by sector: ", expsP, ";  g_- exponents: ", expsM];
      Do[Print["    sector ", c, ":  g_+ = ", istr[Collect[gp[[c]], mu, redW]], "\n              g_- = ", istr[Collect[gm[[c]], mu, redW]]], {c, 8}];
      (* read-offs at mu = 1 *)
      ro1 = {Table[redW[2/L0at1 atW[gp[[c]], 0]], {c, 8}], Table[redW[2/L0at1 atW[gm[[c]], 0]], {c, 8}]};
      okRO1 = Sort[Table[redW /@ ro1[[s]], {s, 2}]] === Sort[Table[redW /@ wrow[idx[pairAt1[[s]]]], {s, 2}]];
      Print["  read-offs at mu = 1: ", N[ro1 /. w -> Exp[2 Pi I/120], 6]];
      check[nm <> ": the two split-sheet read-offs at mu = 1 are exactly the central characters of " <> pairAt1[[1]] <> " and " <> pairAt1[[2]], okRO1];
      (* the doubled-tangency points with a simple sheet: C15^2+C30 at Lambda0 = 2 (from the census), and C10^2+C30 at -2 *)
      If[nm === "C15",
       dtPts = Select[content, #[[2]] == 2 && #[[3]] === "double component" && #[[4]] === {{15, 2}, {30, 1}} &][[All, 1]];
       (* the inner model there is (line through the 4' point) x (tacnode conic with k = 15, 30 whose arms are the other
          split sheet, read-off b_conic, and C30, read-off b30); the conic's critical values are the harmonic combinations
          (2 b_conic + b30)/3 = w^(3-type) and 2 b_conic - b30 = w^(1), so b_conic = (w^(1) + b30)/2 and b30 = (3 w^(3-type) - w^(1))/2;
          and the hairpin/Branch-I contours of the conic need the odd-part condition g_conic'(0)/15^2 = iota30'(0)/30^2 *)
       okDT = True; okHarm = True; okOdd = True;
       Do[Module[{vals, b30, c30, w4, w1, w3, b3type, bconic, sel, gcon, dcon, d30},
          vals = {Table[redW[atW[gp[[c]], j]], {c, 8}], Table[redW[atW[gm[[c]], j]], {c, 8}]};
          c30 = Select[insertions, #[[1]] === "C30" &][[1]]; b30 = Table[redW[atW[c30[[6, c]], j]], {c, 8}];
          w4 = redW /@ wrow[idx["4'"]]; w1 = redW /@ wrow[idx["1"]];
          b3type = First[Select[Select[content, #[[1]] == j && #[[2]] == 2 &][[1, 5]], MemberQ[{"3", "3'"}, #] &]]; w3 = redW /@ wrow[idx[b3type]];
          bconic = redW /@ ((w1 + b30)/2);
          okDT = okDT && Sort[Table[redW /@ vals[[s]], {s, 2}]] === Sort[{w4, bconic}];
          okHarm = okHarm && (redW /@ ((2 bconic + b30)/3 - w3)) === Table[0, {8}] && (redW /@ (b30 - (3 w3 - w1)/2)) === Table[0, {8}];
          sel = If[(redW /@ vals[[1]]) === bconic, 1, 2]; gcon = If[sel == 1, gp, gm];
          dcon = Table[redW[atW[Expand[mu D[gcon[[c]], mu]], j]], {c, 8}]; d30 = Table[redW[atW[Expand[mu D[c30[[6, c]], mu]], j]], {c, 8}];
          okOdd = okOdd && And @@ Table[redW[dcon[[c]]/225 - d30[[c]]/900] === 0, {c, 8}];
          Print["    DT point j=", j, " (3-type ", b3type, "): split read-offs = {w^(4'), (w^(1)+b30)/2}: ", Sort[Table[redW /@ vals[[s]], {s, 2}]] === Sort[{w4, bconic}],
            ";  harmonic identities: ", (redW /@ ((2 bconic + b30)/3 - w3)) === Table[0, {8}], ";  odd-part condition conic/C30: ", And @@ Table[redW[dcon[[c]]/225 - d30[[c]]/900] === 0, {c, 8}]]],
         {j, dtPts}];
       check["C15: at the eight doubled-tangency points C15^2 + C30 the two split-sheet read-offs are exactly w^(4') (the line) and (w^(1) + b30)/2 (the conic arm)", okDT];
       check["C15: the harmonic identities (2 b_conic + b30)/3 = w^(3-type) and b30 = (3 w^(3-type) - w^(1))/2 hold at the eight points", okHarm];
       check["C15: the odd-part condition g_conic'(0)/15^2 = iota30'(0)/30^2 holds in every sector at the eight points", okOdd]];
      AppendTo[out, {nm, k, S, gp, gm}]]]]],
   {cp, comps}];
Put[{"split" -> out, "note" -> "entries {component, k, S_c (sqrt of the discriminant, per sector), g_+ per sector, g_- per sector}: first-order motions of the two split sheets of the doubled component along the sector directions, Laurent polynomials in mu with coefficients in Q(sqrt5) written through w"},
  outDir <> "/e8lg-dbl.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
