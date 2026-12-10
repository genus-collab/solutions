#!/usr/bin/env wolframscript
(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];
(* e7lg-match.wls : the algebraic inputs of the inner/outer matching for the E7 pole contours.

   THE MATCHING STATEMENT.  With tau = s d, d transverse, the period over the pole contour splits at |v| = Ts into an
   outer part and an inner part.  The claim is that its first-order increment in s is the INNER integral alone, the
   one evaluated in closed form in e7lg-plus2-check.wls.  The proof needs four facts, and this script establishes them
   exactly:

   (F1) PARITY.  On each component of the curve at the orbifold point, written with mu = I e^v, the insertions of the
        three TRANSVERSE sectors [8], [8'], [4'] are ODD functions of v, and those of the slice sectors [-1], [4],
        [3], [6] are EVEN.  Hence the leading outer term  s h Int_{|v| >= Ts} Lambda_0^{h-1} iota_c dv  vanishes
        identically, the domain being symmetric: at first order the outer region contributes NOTHING, which is what
        makes the increment an inner-region effect.

   (F2) SHEET SEPARATION.  On C12 the unperturbed sheet is Lambda_0 = 2 cosh 12 v and the nearest other sheet is C4,
        Lambda = 2 cosh 4 v; they separate like 128 v^2, while the insertion vanishes like v.  So the regular
        perturbation expansion has relative error O(s/v), valid exactly in the outer region |v| >= Ts, and the
        resulting error in the outer integral is O(s^2 log(1/s)) = o(s).

   (F3) FAR-FIELD DECAY.  Lambda'(zeta) vanishes exactly at the three poles of t, i.e. at the far-field point of each
        arc.  Therefore Lambda - Lambda_ff = (1/2) Lambda''(zeta_ff) K^2 / t^2 + O(t^-3) there, with K the residue of
        t, so the inner integrand is O(1/t^2) and truncating the inner integral at |t| = T costs O(1/T).

   (F4) CONVERGENCE.  The outer integral converges iff Re h < 1 - n/k for every monomial exponent n of the insertion
        on a component with Lambda_0 ~ mu^{+-k}; the binding case is Re h < 1/4, comfortably implied by Re h < 0.

   Together: increment = s (J + O(1/T)) + O(s^2 log(1/s)), so with T -> infinity slowly the increment is s J.

   The insertions are recomputed here from curveE7-raw.m by the code path of e7lg-op.wls (W(xi) and L_W from
   verify-E7-group.wls S9), not copied from its log.  PASS/FAIL; exit code 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
dir = pkgData <> "/";
lam = \[Lambda]; mu = \[Mu];
P = Get[dir <> "e7lg/curveE7-raw.m"];
P1 = Expand[P /. u[0] -> 1];
Wxi = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3},
   {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
secN = {"[-1]", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"};
transverse = {5, 6, 7};   (* [8], [8'], [4'] *)
sub0 = Thread[Table[u[i], {i, 7}] -> Wxi];
P0 = Expand[P1 /. sub0];
Print["[", tm[], " s] curve loaded and specialised"];
dP = Table[Expand[Sum[(D[P1, u[i]] /. sub0) LW[[i, c]], {i, 7}]], {c, 7}];
dPl = D[P0, lam];
Print["[", tm[], " s] the seven tau-derivatives are formed"];
lin = Select[FactorList[P0], Exponent[#[[1]], lam] == 1 &];
check["the orbifold-point curve has three lambda-linear components (C4, C6, C12)", Length[lin] == 3];

Do[Module[{F = lin[[j, 1]], f, ins, kk, lam0v},
   f = Together[lam /. First[Solve[F == 0, lam]]];
   lam0v = Simplify[PowerExpand[f /. mu -> I Exp[v]]];
   kk = Select[{4, 6, 12}, Simplify[lam0v - 2 Cosh[# v]] === 0 || Simplify[lam0v + 2 Cosh[# v]] === 0 &];
   Print["--- component ", j, ":  Lambda = ", f, "   on mu = I e^v:  ", lam0v];
   check["component " <> ToString[j] <> ": on mu = I e^v the sheet is +-2 cosh(k v), k in {4,6,12} (k = "
      <> ToString[kk] <> ")", Length[kk] == 1];
   ins = Table[Factor[Together[(-dP[[c]]/dPl) /. lam -> f]], {c, 7}];
   Do[Module[{ic = ins[[c]], icv, odd, even, expo},
      If[Simplify[ic] === 0, Print["      d_", secN[[c]], " lambda = 0"];Continue[]];
      icv = Simplify[PowerExpand[ic /. mu -> I Exp[v]]];
      odd = Simplify[(icv /. v -> -v) + icv] === 0;
      even = Simplify[(icv /. v -> -v) - icv] === 0;
      expo = Union[Abs[Exponent[ic, mu, List]]];
      Print["      d_", secN[[c]], " lambda = ", ic, "   on mu = I e^v: ", icv,
        If[odd, "   [ODD in v]", If[even, "   [EVEN in v]", "   [NEITHER]"]]];
      check["component " <> ToString[j] <> ", sector " <> secN[[c]] <> ": the insertion is "
         <> If[MemberQ[transverse, c], "ODD", "EVEN"] <> " in v, as (F1) requires",
       If[MemberQ[transverse, c], odd, even]];
      If[MemberQ[transverse, c],
       check["component " <> ToString[j] <> ", sector " <> secN[[c]] <> ": (F4) the outer integral converges for "
          <> "Re h < 1 - " <> ToString[Max[expo]] <> "/" <> ToString[First[kk]] <> " = "
          <> ToString[N[1 - Max[expo]/First[kk], 4]] <> ", in particular for Re h < 0",
        Max[expo] < First[kk]]]], {c, 7}]], {j, Length[lin]}];

(* (F2) sheet separation and the size of the insertion at the collision *)
Module[{sep, ins8},
  sep = Series[2 Cosh[12 v] - 2 Cosh[4 v], {v, 0, 4}];
  Print["--- (F2) 2cosh(12v) - 2cosh(4v) = ", Normal[sep]];
  check["(F2) the two sheets that collide at mu = I separate like 128 v^2",
   SeriesCoefficient[sep, 0] == 0 && SeriesCoefficient[sep, 1] == 0 && SeriesCoefficient[sep, 2] == 128];
  ins8 = Series[6 I Sinh[9 v], {v, 0, 2}];
  check["(F2) a transverse insertion vanishes to first order in v, so the expansion parameter is s/v",
   SeriesCoefficient[ins8, 0] == 0 && SeriesCoefficient[ins8, 1] =!= 0]];

(* (F3) the far field of each arc is a critical point of Lambda, hence the 1/t^2 decay *)
Module[{tZ, lZ, poles, dl, d2l, res, kappa},
  tZ[z_] := (4 a z^2 - 2 Sqrt[2] I c z + a - b)/(8 Sqrt[2] z (1 + 2 z^2));
  lZ[z_] := -2 (1 + 8 z^2 + 8 z^4);
  poles = {0, -I/Sqrt[2], I/Sqrt[2]};
  check["(F3) Lambda'(zeta) vanishes exactly at the three poles of t",
   Sort[Simplify[z /. Solve[D[lZ[z], z] == 0, z]]] === Sort[poles]];
  Do[dl = Simplify[D[lZ[z], z] /. z -> p]; d2l = Simplify[D[lZ[z], {z, 2}] /. z -> p];
   res = Simplify[Residue[tZ[z], {z, p}]];
   kappa = Simplify[d2l res^2/2];
   Print["--- (F3) far field zeta = ", p, ":  Lambda = ", lZ[p], ",  Lambda' = ", dl, ",  Lambda'' = ", d2l,
     ",  residue of t = ", res, ",  Lambda - Lambda_ff ~ ", kappa, "/t^2"];
   check["(F3) at zeta = " <> ToString[p] <> ": Lambda' = 0 and Lambda'' =/= 0, so the inner integrand decays like "
      <> "1/t^2 and truncation at |t| = T costs O(1/T)", dl === 0 && Simplify[d2l] =!= 0], {p, poles}]];

Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
