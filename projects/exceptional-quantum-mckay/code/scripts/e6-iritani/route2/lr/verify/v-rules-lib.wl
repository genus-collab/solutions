(* v-rules-lib.wl (agent verify): the definitions of v-rules.wls (lines 21-107, copied verbatim) as a library, for v-flip.wls. *)
scr = Global`pkgSP;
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
